// Page: MainQueuePage

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'MainQueuePage';
const STORE = 'antpod_queue';

interface EpisodeRaw {
  episodeTitle: string;
  feedTitle: string;
  dateShort: string;
  dateLong: string;
  duration: string;
}

interface EpisodesFile {
  episodes: EpisodeRaw[];
}

const COLOR_PRIMARY = '#03A9F4';
const COLOR_SURFACE = '#F7F2FA';
const COLOR_ON_SURFACE = '#1F1F1F';
const COLOR_OUTLINE = '#9AA0A6';
const COLOR_DIVIDER = '#E0E0E0';
const COLOR_COVER_BG = '#E8EAED';

@Observed
class QueueEpisodeItem {
  episodeTitle: string = '';
  feedTitle: string = '';
  dateShort: string = '';
  duration: string = '';

  constructor(t: string, f: string, d: string, dur: string) {
    this.episodeTitle = t; this.feedTitle = f; this.dateShort = d; this.duration = dur;
  }
}

@Entry
@Component
struct MainQueuePage {
  @State private episodes: QueueEpisodeItem[] = [];
  @State private locked: boolean = false;
  @State private keepSorted: boolean = false;
  @State private statusMsg: string = '';
  @State private playingTitle: string = '';
  @State private playing: boolean = false;

  @State private overflowOpen: boolean = false;
  @State private sortOpen: boolean = false;
  @State private clearConfirmOpen: boolean = false;
  @State private contextOpen: boolean = false;
  @State private contextIndex: number = -1;
  private dragFrom: number = -1;

  aboutToAppear(): void {
    this.loadEpisodes();
  }

  private async store(): Promise<preferences.Preferences> {
    return await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
  }

  private async loadEpisodes(): Promise<void> {
    try {
      const s = await this.store();
      const saved = await s.get('queue_json', '') as string;
      let raw: EpisodeRaw[];
      if (saved.length > 0) {
        raw = (JSON.parse(saved) as EpisodesFile).episodes;
      } else {
        raw = (await MockDataSource.loadJson<EpisodesFile>(this, 'mock_episodes.json')).episodes;
      }
      this.episodes = raw.map((e: EpisodeRaw) => new QueueEpisodeItem(e.episodeTitle, e.feedTitle, e.dateShort, e.duration));
      this.locked = await s.get('locked', false) as boolean;
      this.keepSorted = await s.get('keep_sorted', false) as boolean;
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.episodes = [];
    }
  }

  // Persist immediately after each mutation so order survives app restart
  // (spec 整页约束: 退出应用再进入，队列内容和顺序保持不变).
  private async save(): Promise<void> {
    try {
      const s = await this.store();
      const raw: EpisodeRaw[] = this.episodes.map((e: QueueEpisodeItem) => {
        const r: EpisodeRaw = { episodeTitle: e.episodeTitle, feedTitle: e.feedTitle,
          dateShort: e.dateShort, dateLong: e.dateShort, duration: e.duration };
        return r;
      });
      const f: EpisodesFile = { episodes: raw };
      await s.put('queue_json', JSON.stringify(f));
      await s.put('locked', this.locked);
      await s.put('keep_sorted', this.keepSorted);
      await s.flush();
    } catch (e) {
      hilog.error(0x0000, TAG, 'save failed: %{public}s', String(e));
    }
  }

  private totalMinutes(): number {
    let mins = 0;
    for (const e of this.episodes) {
      const m = parseInt(e.duration, 10);
      if (!isNaN(m)) { mins += m; }
    }
    return mins;
  }

  private infoBarText(): string {
    return `${this.episodes.length} episodes · Time left: ${this.totalMinutes()} minutes`;
  }

  private play(index: number): void {
    if (index < 0 || index >= this.episodes.length) { return; }
    this.playingTitle = this.episodes[index].episodeTitle;
    this.playing = true;
  }

  private toggleLock(): void {
    this.locked = !this.locked;
    this.statusMsg = this.locked ? 'Queue locked' : 'Queue unlocked';
    this.overflowOpen = false;
    this.save();
  }

  private moveTo(index: number, dest: number): void {
    if (index < 0 || index >= this.episodes.length) { return; }
    const arr = this.episodes.slice();
    const moved = arr.splice(index, 1)[0];
    arr.splice(dest, 0, moved);
    this.episodes = arr;
    this.save();
  }

  private openContext(index: number): void {
    this.contextIndex = index;
    this.contextOpen = true;
  }

  // Reorder driven by a vertical pan on the drag handle (场景三 step 1). A quick
  // pan moves the row; a hold-without-move on the row body opens the context
  // menu (场景四) — the two gestures don't collide. Row pitch ≈ 338 px.
  private onReorder(from: number, offsetY: number): void {
    const pitch = 338;
    const delta = Math.round(offsetY / pitch);
    if (delta === 0) { return; }
    let dest = from + delta;
    if (dest < 0) { dest = 0; }
    if (dest > this.episodes.length - 1) { dest = this.episodes.length - 1; }
    this.moveTo(from, dest);
  }

  private applySort(mode: string): void {
    const arr = this.episodes.slice();
    arr.sort((a: QueueEpisodeItem, b: QueueEpisodeItem) => {
      const r: number = a.dateShort < b.dateShort ? -1 : (a.dateShort > b.dateShort ? 1 : 0);
      return mode === 'newest' ? (0 - r) : r;
    });
    this.episodes = arr;
    this.sortOpen = false;
    this.save();
  }

  private clearQueue(): void {
    this.episodes = [];
    this.clearConfirmOpen = false;
    this.save();
  }

  @Builder
  TopToolbar() {
    Row() {
      Text('Queue').fontSize(22).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
        .layoutWeight(1).padding({ left: 16 });
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('🔍').fontSize(18).fontColor('#FFFFFF');
      }.accessibilityText('Search').backgroundColor(Color.Transparent).width(48).height(48);
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('⋮').fontSize(22).fontColor('#FFFFFF').fontWeight(FontWeight.Bold);
      }.accessibilityText('More options').backgroundColor(Color.Transparent).width(48).height(48)
        .margin({ right: 8 })
        .onClick(() => { this.overflowOpen = !this.overflowOpen; });
    }
    .width('100%').height(64).alignItems(VerticalAlign.Center).backgroundColor(COLOR_PRIMARY);
  }

  @Builder
  MenuItem(label: string, onTap: () => void) {
    Text(label).width('100%').fontSize(15).fontColor(COLOR_ON_SURFACE)
      .padding({ left: 24, right: 24, top: 14, bottom: 14 })
      .onClick(() => onTap());
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column() {
        this.TopToolbar();

        if (this.statusMsg.length > 0) {
          Text(this.statusMsg).width('100%').fontSize(13).fontColor('#FFFFFF')
            .backgroundColor('#323232').padding({ left: 16, top: 8, bottom: 8 });
        }

        Row() {
          Text(this.infoBarText()).fontSize(13).fontColor(COLOR_OUTLINE).padding({ left: 16, right: 16 });
        }.width('100%').height(36).alignItems(VerticalAlign.Center).backgroundColor(COLOR_SURFACE);

        List() {
          ForEach(this.episodes, (item: QueueEpisodeItem, index: number) => {
            ListItem() {
              QueueEpisodeRow({
                item: item, rowIndex: index, locked: this.locked,
                onRowTap: (i: number) => this.play(i),
                onLongPressTap: (i: number) => this.openContext(i),
                onReorder: (i: number, dy: number) => this.onReorder(i, dy)
              });
            }
          }, (item: QueueEpisodeItem, index: number) => `${index}-${item.episodeTitle}`);
        }
        .layoutWeight(1).width('100%').divider({ strokeWidth: 0.5, color: COLOR_DIVIDER })
        .editMode(!this.locked)
        .onItemDragStart((event: ItemDragInfo, itemIndex: number) => {
          if (this.locked) { return; }
          this.dragFrom = itemIndex;
          return this.DragPreview(this.episodes[itemIndex]);
        })
        .onItemDrop((event: ItemDragInfo, itemIndex: number, insertIndex: number, isSuccess: boolean) => {
          if (isSuccess && !this.locked && this.dragFrom >= 0) {
            this.moveTo(this.dragFrom, insertIndex < this.episodes.length ? insertIndex : this.episodes.length - 1);
          }
        });

        // Mini player control bar (场景二)
        if (this.playing) {
          Row() {
            Text(this.playingTitle).fontSize(13).fontColor(COLOR_ON_SURFACE).layoutWeight(1)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).padding({ left: 16 });
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Text('⏸').fontSize(20).fontColor(COLOR_ON_SURFACE);
            }.accessibilityText('Pause').backgroundColor(Color.Transparent).width(48).height(48).margin({ right: 8 })
              .onClick(() => { this.playing = false; });
          }.width('100%').height(56).alignItems(VerticalAlign.Center)
            .backgroundColor('#FFFFFF').border({ width: { top: 0.5 }, color: COLOR_DIVIDER });
        }

        this.BottomNavigation();
      }
      .width('100%').height('100%').backgroundColor(COLOR_SURFACE);

      // ── overlays ──────────────────────────────────────────────────
      if (this.overflowOpen) {
        Column() {
          this.MenuItem('Refresh', () => { this.overflowOpen = false; this.statusMsg = 'Refreshing'; });
          this.MenuItem('Lock queue', () => this.toggleLock());
          this.MenuItem('Sort', () => { this.overflowOpen = false; this.sortOpen = true; });
          this.MenuItem('Clear queue', () => { this.overflowOpen = false; this.clearConfirmOpen = true; });
        }
        .width(220).backgroundColor('#FFFFFF').borderRadius(8)
        .margin({ top: 64 }).alignSelf(ItemAlign.End)
        .shadow({ radius: 8, color: '#40000000' });
      }

      if (this.sortOpen) {
        Column() {
          Text('Sort').fontSize(18).fontWeight(FontWeight.Bold).fontColor(COLOR_ON_SURFACE).padding(16);
          this.MenuItem('Date (newest first)', () => this.applySort('newest'));
          this.MenuItem('Date (oldest first)', () => this.applySort('oldest'));
          this.MenuItem('Smart shuffle', () => this.applySort('oldest'));
          Row() {
            Toggle({ type: ToggleType.Checkbox, isOn: this.keepSorted })
              .hitTestBehavior(HitTestMode.None);
            Text('Keep sorted').fontSize(15).fontColor(COLOR_ON_SURFACE).margin({ left: 8 });
          }.padding(16).onClick(() => { this.keepSorted = !this.keepSorted; this.save(); });
          this.MenuItem('Close', () => { this.sortOpen = false; });
        }
        .width(320).backgroundColor('#FFFFFF').borderRadius(12).margin({ top: 200 });
      }

      if (this.clearConfirmOpen) {
        Column() {
          Text('Clear queue?').fontSize(16).fontColor(COLOR_ON_SURFACE).padding(20);
          Row() {
            Text('Cancel').fontSize(15).fontColor(COLOR_PRIMARY).padding(16)
              .onClick(() => { this.clearConfirmOpen = false; });
            Text('Confirm').fontSize(15).fontColor(COLOR_PRIMARY).padding(16)
              .onClick(() => this.clearQueue());
          }.justifyContent(FlexAlign.End).width('100%');
        }
        .width(320).backgroundColor('#FFFFFF').borderRadius(12).margin({ top: 240 });
      }

      if (this.contextOpen) {
        Column() {
          if (!this.keepSorted) {
            this.MenuItem('Move to top', () => { this.moveTo(this.contextIndex, 0); this.contextOpen = false; });
            this.MenuItem('Move to bottom', () => { this.moveTo(this.contextIndex, this.episodes.length - 1); this.contextOpen = false; });
          }
          this.MenuItem('Multi select', () => { this.contextOpen = false; });
        }
        .width(260).backgroundColor('#FFFFFF').borderRadius(8).margin({ top: 300 })
        .shadow({ radius: 8, color: '#40000000' });
      }
    }
    .width('100%').height('100%');
  }

  @Builder
  DragPreview(item: QueueEpisodeItem) {
    Text(item.episodeTitle).fontSize(15).fontColor(COLOR_ON_SURFACE).padding(14).backgroundColor('#F0F0F0');
  }

  @Builder
  BottomNavigation() {
    Row() {
      ForEach(['Home', 'Queue', 'Inbox', 'Subscriptions', 'More'], (label: string) => {
        Text(label).fontSize(12)
          .fontColor(label === 'Queue' ? COLOR_PRIMARY : COLOR_ON_SURFACE)
          .layoutWeight(1).height('100%').textAlign(TextAlign.Center);
      }, (label: string) => label);
    }
    .width('100%').height(64).backgroundColor('#FFFFFF').border({ width: { top: 0.5 }, color: COLOR_DIVIDER });
  }
}

@Component
struct QueueEpisodeRow {
  @ObjectLink item: QueueEpisodeItem;
  @Prop rowIndex: number;
  @Prop locked: boolean;
  onRowTap: (i: number) => void = () => {};
  onLongPressTap: (i: number) => void = () => {};
  onReorder: (i: number, offsetY: number) => void = () => {};

  build() {
    Row() {
      if (!this.locked) {
        // Plain handle (no gesture) so a long-press-drag here initiates the
        // List's native item-drag without competing with the content-area
        // long-press (which opens the context menu).
        Text('≡').fontSize(20).fontColor(COLOR_OUTLINE).width(28).textAlign(TextAlign.Center)
          .margin({ left: 4, right: 4 }).accessibilityText('Drag handle');
      }
      Stack() {
        Text(this.item.feedTitle).fontSize(11).fontColor(COLOR_ON_SURFACE).maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis }).textAlign(TextAlign.Center).padding(4);
      }.width(72).height(72).margin({ left: 4, right: 16 }).backgroundColor(COLOR_COVER_BG).borderRadius(4);

      Column({ space: 4 }) {
        Text(this.item.dateShort).fontSize(12).fontColor(COLOR_OUTLINE);
        Text(this.item.episodeTitle).fontSize(15).fontWeight(FontWeight.Medium).fontColor(COLOR_ON_SURFACE)
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis });
        Text(this.item.duration).fontSize(11).fontColor(COLOR_OUTLINE);
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start).padding({ right: 12 })
      // Long-press on the content area opens the context menu (场景四); the
      // handle is left gesture-free so its long-press-drag does native reorder.
      .gesture(LongPressGesture({ repeat: false }).onAction(() => this.onLongPressTap(this.rowIndex)));
    }
    .width('100%').padding({ top: 12, bottom: 12 }).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF')
    .onClick(() => this.onRowTap(this.rowIndex));
  }
}
