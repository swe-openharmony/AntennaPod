import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { fileIo } from '@kit.CoreFileKit';

export const LIFECYCLE_STORE = 'antpod_episode_lifecycle';
export const AUDIO_FILE_NAME = 'lifecycle-episode.mp3';

export interface EpisodeData {
  title: string;
  date: string;
  publishedAt: number;
  declaredDuration: string;
  description: string;
  enclosureUrl: string;
  enclosureType: string;
}

export interface FeedData {
  url: string;
  title: string;
  author: string;
  description: string;
  episodes: EpisodeData[];
}

export interface LifecycleState {
  subscribed: boolean;
  feed: FeedData | null;
  downloadedTitle: string;
  actualDurationMs: number;
  playedTitle: string;
  playedOnly: boolean;
}

export function emptyLifecycleState(): LifecycleState {
  return {
    subscribed: false,
    feed: null,
    downloadedTitle: '',
    actualDurationMs: 0,
    playedTitle: '',
    playedOnly: false
  };
}

async function openStore(context: common.UIAbilityContext): Promise<preferences.Preferences> {
  return await preferences.getPreferences(context, { name: LIFECYCLE_STORE });
}

export async function readLifecycleState(context: common.UIAbilityContext): Promise<LifecycleState> {
  const store = await openStore(context);
  const subscribed = await store.get('subscribed', false) as boolean;
  const feedJson = await store.get('feedJson', '') as string;
  let feed: FeedData | null = null;
  if (feedJson.length > 0) {
    try {
      feed = JSON.parse(feedJson) as FeedData;
      if (!feed || !feed.title || !feed.author || !feed.description || !feed.url ||
          !feed.episodes || feed.episodes.length !== 4) {
        feed = null;
      }
    } catch (_error) {
      feed = null;
    }
  }
  return {
    subscribed: subscribed && feed !== null,
    feed: feed,
    downloadedTitle: await store.get('downloadedTitle', '') as string,
    actualDurationMs: await store.get('actualDurationMs', 0) as number,
    playedTitle: await store.get('playedTitle', '') as string,
    playedOnly: await store.get('playedOnly', false) as boolean
  };
}

export async function writeLifecycleState(
  context: common.UIAbilityContext,
  state: LifecycleState
): Promise<void> {
  const store = await openStore(context);
  await store.put('subscribed', state.subscribed);
  await store.put('feedJson', state.feed ? JSON.stringify(state.feed) : '');
  await store.put('downloadedTitle', state.downloadedTitle);
  await store.put('actualDurationMs', state.actualDurationMs);
  await store.put('playedTitle', state.playedTitle);
  await store.put('playedOnly', state.playedOnly);
  await store.flush();
}

export function downloadedAudioPath(context: common.UIAbilityContext): string {
  return `${context.filesDir}/${AUDIO_FILE_NAME}`;
}

export async function removeDownloadedAudio(context: common.UIAbilityContext): Promise<void> {
  const path = downloadedAudioPath(context);
  if (await fileIo.access(path)) {
    await fileIo.unlink(path);
  }
}
