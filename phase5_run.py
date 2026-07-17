"""Phase 5 sanity loop for AntennaPod. Serial, device-bound."""
import json
import os
import subprocess
import sys
import time
from pathlib import Path

HDC = r"D:\Program Files\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
SERIAL = "127.0.0.1:5555"
BUNDLE = "com.antennapod.hmos"
ABILITY = "EntryAbility"
ARTEFACTS = Path(r"D:\HomeTrans\spec_to_app\harmony\opus-4.7\AntennaPod\phase5_artefacts")
ARTEFACTS.mkdir(parents=True, exist_ok=True)

TASKS = [
    ("main_add_podcast", "MainAddPodcastPage"),
    ("main_downloads", "MainDownloadsPage"),
    ("main_episodes", "MainEpisodesPage"),
    ("main_favorites", "MainFavoritesPage"),
    ("main_history", "MainHistoryPage"),
    ("main_home", "MainHomePage"),
    ("main_inbox", "MainInboxPage"),
    ("main_queue", "MainQueuePage"),
    ("main_statistics", "MainStatisticsPage"),
    ("main_subscriptions", "MainSubscriptionsPage"),
    ("pref_auto_deletion", "PrefAutoDeletionPage"),
    ("pref_downloads", "PrefDownloadsPage"),
    ("pref_import_export", "PrefImportExportPage"),
    ("pref_main", "PrefMainPage"),
    ("pref_playback", "PrefPlaybackPage"),
    ("pref_swipe", "PrefSwipePage"),
    ("pref_user_interface", "PrefUserInterfacePage"),
    ("preference_root", "PreferenceRootPage"),
    ("online_feed_view", "OnlineFeedViewPage"),
]


def run(args, capture=True, timeout=60):
    """Run a subprocess call; return (rc, stdout, stderr)."""
    try:
        p = subprocess.run(args, capture_output=capture, text=True, timeout=timeout)
        return p.returncode, p.stdout or "", p.stderr or ""
    except subprocess.TimeoutExpired:
        return -1, "", "TIMEOUT"


def hdc_shell(cmd, timeout=30):
    return run([HDC, "-t", SERIAL, "shell", cmd], timeout=timeout)


def hdc_recv(remote, local, timeout=30):
    return run([HDC, "-t", SERIAL, "file", "recv", remote, local], timeout=timeout)


def aa_start(page_name):
    cmd = f"aa start -a {ABILITY} -b {BUNDLE} --ps targetPage pages/{page_name}"
    return hdc_shell(cmd)


def get_foreground():
    rc, out, err = hdc_shell("aa dump -a")
    return out + "\n" + err


def collect_page_paths(node, acc):
    if isinstance(node, dict):
        attrs = node.get("attributes") or {}
        pp = attrs.get("pagePath")
        if pp:
            acc.add(pp)
        for v in node.values():
            if isinstance(v, (dict, list)):
                collect_page_paths(v, acc)
    elif isinstance(node, list):
        for item in node:
            collect_page_paths(item, acc)


def count_widgets(node):
    """Count all nodes in the tree."""
    if isinstance(node, dict):
        n = 1
        for v in node.values():
            if isinstance(v, (dict, list)):
                n += count_widgets(v)
        return n
    elif isinstance(node, list):
        return sum(count_widgets(x) for x in node)
    return 0


def run_task(task_id, page_name):
    result = {"task_id": task_id, "page_name": page_name}
    dump_path = ARTEFACTS / f"{task_id}.json"
    shot_path = ARTEFACTS / f"{task_id}.jpeg"
    meta_path = ARTEFACTS / f"{task_id}_meta.json"

    # a. launch via Method A
    rc, out, err = aa_start(page_name)
    result["aa_start_rc"] = rc
    result["aa_start_out"] = (out + err).strip()[:300]

    # b. wait for render
    time.sleep(3)

    # c. dump UI tree -> /data/local/tmp/window.json
    # Remove previous remote file first to detect failures
    hdc_shell("rm -f /data/local/tmp/window.json")
    rc_d, out_d, err_d = hdc_shell("uitest dumpLayout -p /data/local/tmp/window.json", timeout=45)
    result["uitest_out"] = (out_d + err_d).strip()[:300]
    # try to recv
    if dump_path.exists():
        dump_path.unlink()
    rc_r, out_r, err_r = hdc_recv("/data/local/tmp/window.json", str(dump_path))
    result["recv_dump_out"] = (out_r + err_r).strip()[:300]

    # d. screenshot
    hdc_shell("rm -f /data/local/tmp/screen.jpeg")
    rc_s, out_s, err_s = hdc_shell("snapshot_display -f /data/local/tmp/screen.jpeg", timeout=30)
    result["snapshot_out"] = (out_s + err_s).strip()[:300]
    if shot_path.exists():
        shot_path.unlink()
    rc_rs, out_rs, err_rs = hdc_recv("/data/local/tmp/screen.jpeg", str(shot_path))
    result["recv_shot_out"] = (out_rs + err_rs).strip()[:300]

    # e. verify artefacts
    dump_ok = dump_path.exists() and dump_path.stat().st_size > 0
    shot_ok = shot_path.exists() and shot_path.stat().st_size > 0
    result["dump_exists"] = dump_ok
    result["dump_bytes"] = dump_path.stat().st_size if dump_ok else 0
    result["screenshot_exists"] = shot_ok
    result["screenshot_bytes"] = shot_path.stat().st_size if shot_ok else 0

    if not (dump_ok and shot_ok):
        result["passed"] = False
        result["reason"] = "artefact_capture_failed"
        result["dump_path"] = str(dump_path)
        result["screenshot_path"] = str(shot_path)
        meta_path.write_text(json.dumps(result, indent=2))
        return result

    # f. gates
    # parse dump JSON
    try:
        dump_json = json.loads(dump_path.read_text(encoding="utf-8"))
    except Exception as e:
        result["passed"] = False
        result["reason"] = f"dump_parse_failed:{e}"
        meta_path.write_text(json.dumps(result, indent=2))
        return result

    widget_count = count_widgets(dump_json)
    page_paths = set()
    collect_page_paths(dump_json, page_paths)

    result["widget_count"] = widget_count
    result["page_paths_found"] = sorted(page_paths)

    fg = get_foreground()
    # HMOS aa dump -a format: "Mission ID #N  mission name #[#<bundle>:<module>:<ability>]"
    # and a few lines later "state #FOREGROUND". Match bundle+ability appearing together
    # with FOREGROUND context.
    expected_token = f"{BUNDLE}:entry:{ABILITY}"
    fg_ok = expected_token in fg and "FOREGROUND" in fg
    result["foreground_ability"] = f"{BUNDLE}/{ABILITY}" if fg_ok else "MISMATCH"
    result["foreground_match_token"] = expected_token

    gate_widget = widget_count >= 5
    gate_screenshot = result["screenshot_bytes"] >= 30000
    expected_pp = f"pages/{page_name}"
    gate_pageid = expected_pp in page_paths

    gates = {
        "foreground": fg_ok,
        "widget_count_ge_5": gate_widget,
        "screenshot_bytes_ge_30000": gate_screenshot,
        "page_identity": gate_pageid,
    }
    result["gate_results"] = gates
    result["passed"] = all(gates.values())
    if not result["passed"]:
        reasons = [k for k, v in gates.items() if not v]
        result["reason"] = "gate_failed:" + ",".join(reasons)
        result["dump_path"] = str(dump_path)
        result["screenshot_path"] = str(shot_path)

    meta_path.write_text(json.dumps(result, indent=2))
    return result


def main():
    passed = []
    failed = []
    for task_id, page_name in TASKS:
        print(f"\n=== {task_id} ({page_name}) ===", flush=True)
        r = run_task(task_id, page_name)
        print(json.dumps({k: r[k] for k in r if k in ("passed", "widget_count", "screenshot_bytes", "page_paths_found", "foreground_ability", "reason", "gate_results")}, indent=2), flush=True)
        if r.get("passed"):
            passed.append(task_id)
        else:
            failed.append({
                "task_id": task_id,
                "reason": r.get("reason", "unknown"),
                "dump_path": str(ARTEFACTS / f"{task_id}.json"),
                "screenshot_path": str(ARTEFACTS / f"{task_id}.jpeg"),
                "page_paths_found": r.get("page_paths_found"),
                "widget_count": r.get("widget_count"),
            })

    summary = {"passed": passed, "failed": failed, "total": len(TASKS)}
    (ARTEFACTS / "_summary.json").write_text(json.dumps(summary, indent=2))
    print(f"\n=== SUMMARY: {len(passed)}/{len(TASKS)} pass, {len(failed)} fail ===", flush=True)
    for f in failed:
        print(f"  FAIL {f['task_id']}: {f['reason']}", flush=True)


if __name__ == "__main__":
    main()
