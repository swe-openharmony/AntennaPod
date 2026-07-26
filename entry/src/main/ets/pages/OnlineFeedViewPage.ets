import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { media } from '@kit.MediaKit';
import { http } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  downloadedAudioPath,
  emptyLifecycleState,
  EpisodeData,
  FeedData,
  LifecycleState,
  readLifecycleState,
  removeDownloadedAudio,
  writeLifecycleState
} from '../common/EpisodeLifecycleStore';

const TAG = 'EpisodeLifecycle';
const EXPECTED_EPISODE_COUNT = 4;
const MAX_FEED_BYTES = 512 * 1024;
const MAX_AUDIO_BYTES = 8 * 1024 * 1024;

@Entry
@Component
struct OnlineFeedViewPage {
  @State private feedUrl: string = '';
  @State private loading: boolean = false;
  @State private loaded: boolean = false;
  @State private subscribed: boolean = false;
  @State private selectedTitle: string = '';
  @State private downloadedTitle: string = '';
  @State private actualDurationMs: number = 0;
  @State private playedTitle: string = '';
  @State private playedOnly: boolean = false;
  @State private filterOpen: boolean = false;
  @State private deleteOpen: boolean = false;
  @State private confirmDelete: boolean = false;
  @State private status: string = '';
  @State private feedTitle: string = '';
  @State private feedAuthor: string = '';
  @State private feedDescription: string = '';
  @State private episodes: EpisodeData[] = [];

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    const routedUrl = params ? params['feedUrl'] : undefined;
    if (typeof routedUrl === 'string') {
      this.feedUrl = routedUrl;
    }
    this.restore();
  }

  private context(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private snapshot(): LifecycleState {
    const feed: FeedData | null = this.loaded ? {
      url: this.feedUrl,
      title: this.feedTitle,
      author: this.feedAuthor,
      description: this.feedDescription,
      episodes: this.episodes.slice()
    } : null;
    return {
      subscribed: this.subscribed,
      feed: feed,
      downloadedTitle: this.downloadedTitle,
      actualDurationMs: this.actualDurationMs,
      playedTitle: this.playedTitle,
      playedOnly: this.playedOnly
    };
  }

  private applyState(state: LifecycleState): void {
    this.subscribed = state.subscribed;
    this.downloadedTitle = state.downloadedTitle;
    this.actualDurationMs = state.actualDurationMs;
    this.playedTitle = state.playedTitle;
    this.playedOnly = state.playedOnly;
    if (state.feed) {
      this.feedUrl = state.feed.url;
      this.feedTitle = state.feed.title;
      this.feedAuthor = state.feed.author;
      this.feedDescription = state.feed.description;
      this.episodes = state.feed.episodes.slice();
      this.loaded = true;
    }
  }

  private async restore(): Promise<void> {
    try {
      const state = await readLifecycleState(this.context());
      if (state.subscribed && state.feed) {
        this.applyState(state);
        return;
      }
      if (this.feedUrl.length > 0) {
        await this.loadFeed();
      }
    } catch (error) {
      hilog.error(0x0000, TAG, 'restore failed: %{public}s', String(error));
      this.failVisible('Unable to restore subscription');
    }
  }

  private failVisible(message: string): void {
    this.loading = false;
    this.loaded = false;
    this.feedTitle = '';
    this.feedAuthor = '';
    this.feedDescription = '';
    this.episodes = [];
    this.status = message;
  }

  private decodeXml(value: string): string {
    return value
      .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
      .replace(/&amp;/g, '&')
      .replace(/&lt;/g, '<')
      .replace(/&gt;/g, '>')
      .replace(/&quot;/g, '"')
      .replace(/&#39;|&apos;/g, "'")
      .trim();
  }

  private tagValue(xml: string, tag: string): string {
    const expression = new RegExp(`<${tag}(?:\\s[^>]*)?>([\\s\\S]*?)<\\/${tag}>`, 'i');
    const match = expression.exec(xml);
    return match && match[1] ? this.decodeXml(match[1]) : '';
  }

  private enclosureValue(xml: string, attribute: string): string {
    const expression = new RegExp(`<enclosure[^>]*\\s${attribute}\\s*=\\s*(["'])(.*?)\\1`, 'i');
    const match = expression.exec(xml);
    return match && match[2] ? this.decodeXml(match[2]) : '';
  }

  private formatDate(pubDate: string): string {
    const timestamp = Date.parse(pubDate);
    if (!Number.isFinite(timestamp)) {
      return '';
    }
    const date = new Date(timestamp);
    const months: string[] = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return `${months[date.getUTCMonth()]} ${date.getUTCDate()}, ${date.getUTCFullYear()}`;
  }

  private normalizeDuration(value: string): string {
    const parts = value.trim().split(':');
    if (parts.length !== 2 && parts.length !== 3) {
      return '';
    }
    const values: number[] = parts.map((part: string) => Number(part));
    if (values.some((part: number) => !Number.isInteger(part) || part < 0)) {
      return '';
    }
    const hours = parts.length === 3 ? values[0] : 0;
    const minutes = parts.length === 3 ? values[1] : values[0];
    const seconds = parts.length === 3 ? values[2] : values[1];
    if (minutes > 59 || seconds > 59) {
      return '';
    }
    return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
  }

  private parseFeed(xml: string, url: string): FeedData {
    const channelStart = xml.search(/<channel(?:\s[^>]*)?>/i);
    const channelEnd = xml.search(/<\/channel>/i);
    if (channelStart < 0 || channelEnd <= channelStart) {
      throw new Error('RSS channel is missing');
    }
    const channel = xml.slice(channelStart, channelEnd);
    const firstItem = channel.search(/<item(?:\s[^>]*)?>/i);
    const metadata = firstItem >= 0 ? channel.slice(0, firstItem) : channel;
    const title = this.tagValue(metadata, 'title');
    const author = this.tagValue(metadata, 'itunes:author') || this.tagValue(metadata, 'author');
    const description = this.tagValue(metadata, 'description');
    const itemExpression = /<item(?:\s[^>]*)?>([\s\S]*?)<\/item>/gi;
    const episodes: EpisodeData[] = [];
    let match: RegExpExecArray | null = itemExpression.exec(channel);
    while (match) {
      const item = match[1];
      const episodeTitle = this.tagValue(item, 'title');
      const pubDate = this.tagValue(item, 'pubDate');
      const publishedAt = Date.parse(pubDate);
      const date = this.formatDate(pubDate);
      const declaredDuration = this.normalizeDuration(this.tagValue(item, 'itunes:duration'));
      const episodeDescription = this.tagValue(item, 'description');
      const enclosureUrl = this.enclosureValue(item, 'url');
      const enclosureType = this.enclosureValue(item, 'type');
      if (!episodeTitle || !date || !Number.isFinite(publishedAt) || !declaredDuration ||
          !episodeDescription || !enclosureUrl || !/^https?:\/\//i.test(enclosureUrl) ||
          !enclosureType.toLowerCase().startsWith('audio/')) {
        throw new Error('RSS episode metadata is invalid');
      }
      episodes.push({
        title: episodeTitle,
        date: date,
        publishedAt: publishedAt,
        declaredDuration: declaredDuration,
        description: episodeDescription,
        enclosureUrl: enclosureUrl,
        enclosureType: enclosureType
      });
      match = itemExpression.exec(channel);
    }
    if (!title || !author || !description || episodes.length !== EXPECTED_EPISODE_COUNT) {
      throw new Error('RSS channel metadata or episode count is invalid');
    }
    episodes.sort((left: EpisodeData, right: EpisodeData) => right.publishedAt - left.publishedAt);
    return { url: url, title: title, author: author, description: description, episodes: episodes };
  }

  private async loadFeed(): Promise<void> {
    const url = this.feedUrl.trim();
    if (!/^https?:\/\//i.test(url)) {
      this.failVisible('Unable to load feed: invalid RSS address');
      return;
    }
    this.loading = true;
    this.status = 'Loading feed';
    const request = http.createHttp();
    try {
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 5000,
        readTimeout: 10000,
        usingCache: false
      });
      if (Number(response.responseCode) < 200 || Number(response.responseCode) >= 300 ||
          typeof response.result !== 'string' || response.result.length === 0 ||
          response.result.length > MAX_FEED_BYTES) {
        throw new Error(`RSS HTTP response is invalid: ${response.responseCode}`);
      }
      const feed = this.parseFeed(response.result, url);
      this.feedUrl = feed.url;
      this.feedTitle = feed.title;
      this.feedAuthor = feed.author;
      this.feedDescription = feed.description;
      this.episodes = feed.episodes.slice();
      this.loaded = true;
      this.status = 'Feed loaded';
    } catch (error) {
      hilog.error(0x0000, TAG, 'feed fetch/parse failed: %{public}s', String(error));
      this.failVisible('Unable to load feed: invalid RSS content');
    } finally {
      this.loading = false;
      request.destroy();
    }
  }

  private async subscribe(): Promise<void> {
    if (!this.loaded || this.episodes.length !== EXPECTED_EPISODE_COUNT) {
      this.failVisible('Unable to subscribe: feed is not valid');
      return;
    }
    this.loading = true;
    try {
      const state = this.snapshot();
      state.subscribed = true;
      await writeLifecycleState(this.context(), state);
      this.subscribed = true;
      this.status = 'Subscribed';
    } catch (error) {
      hilog.error(0x0000, TAG, 'subscribe persistence failed: %{public}s', String(error));
      this.status = 'Unable to save subscription';
    }
    this.loading = false;
  }

  private selectedEpisode(): EpisodeData | null {
    return this.episodes.find((episode: EpisodeData) => episode.title === this.selectedTitle) || null;
  }

  private isMp3(bytes: ArrayBuffer): boolean {
    if (bytes.byteLength < 4) {
      return false;
    }
    const data = new Uint8Array(bytes);
    return (data[0] === 0x49 && data[1] === 0x44 && data[2] === 0x33) ||
      (data[0] === 0xFF && (data[1] & 0xE0) === 0xE0);
  }

  private responseContentType(header: Object): string {
    const values = header as Record<string, Object>;
    for (const key of Object.keys(values)) {
      if (key.toLowerCase() === 'content-type') {
        return String(values[key]).toLowerCase();
      }
    }
    return '';
  }

  private async deriveMediaDuration(path: string, length: number): Promise<number> {
    const file = await fileIo.open(path, fileIo.OpenMode.READ_ONLY);
    let extractor: media.AVMetadataExtractor | null = null;
    try {
      extractor = await media.createAVMetadataExtractor();
      extractor.fdSrc = { fd: file.fd, offset: 0, length: length };
      const metadata = await extractor.fetchMetadata();
      const durationMs = metadata.duration ? Number(metadata.duration) : 0;
      if (!Number.isFinite(durationMs) || durationMs <= 0) {
        throw new Error('downloaded audio has no valid media duration');
      }
      return Math.round(durationMs);
    } finally {
      if (extractor) {
        await extractor.release();
      }
      fileIo.closeSync(file);
    }
  }

  private async downloadSelected(): Promise<void> {
    const episode = this.selectedEpisode();
    if (!episode || this.downloadedTitle === episode.title) {
      return;
    }
    this.loading = true;
    this.status = 'Downloading';
    const request = http.createHttp();
    const path = downloadedAudioPath(this.context());
    try {
      const response = await request.request(episode.enclosureUrl, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.ARRAY_BUFFER,
        connectTimeout: 5000,
        readTimeout: 15000,
        usingCache: false
      });
      if (Number(response.responseCode) < 200 || Number(response.responseCode) >= 300 ||
          !(response.result instanceof ArrayBuffer)) {
        throw new Error(`audio HTTP response is invalid: ${response.responseCode}`);
      }
      const bytes = response.result as ArrayBuffer;
      const contentType = this.responseContentType(response.header);
      if (bytes.byteLength === 0 || bytes.byteLength > MAX_AUDIO_BYTES || !this.isMp3(bytes) ||
          (contentType.length > 0 && !contentType.includes('audio/') &&
           !contentType.includes('mpeg') && !contentType.includes('octet-stream'))) {
        throw new Error('downloaded response is not valid MP3 audio');
      }
      const file = await fileIo.open(
        path,
        fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC
      );
      try {
        const written = await fileIo.write(file.fd, bytes);
        if (written !== bytes.byteLength) {
          throw new Error(`incomplete audio write: ${written}/${bytes.byteLength}`);
        }
        await fileIo.fsync(file.fd);
      } finally {
        fileIo.closeSync(file);
      }
      const durationMs = await this.deriveMediaDuration(path, bytes.byteLength);
      const state = this.snapshot();
      state.downloadedTitle = episode.title;
      state.actualDurationMs = durationMs;
      await writeLifecycleState(this.context(), state);
      this.downloadedTitle = episode.title;
      this.actualDurationMs = durationMs;
      this.status = 'Download complete';
    } catch (error) {
      hilog.error(0x0000, TAG, 'audio download/validation failed: %{public}s', String(error));
      try {
        await removeDownloadedAudio(this.context());
      } catch (_cleanupError) {
      }
      this.status = 'Download failed';
    } finally {
      this.loading = false;
      request.destroy();
    }
  }

  private async markPlayed(): Promise<void> {
    const episode = this.selectedEpisode();
    if (!episode) {
      return;
    }
    this.loading = true;
    try {
      const state = this.snapshot();
      state.playedTitle = episode.title;
      await writeLifecycleState(this.context(), state);
      this.playedTitle = episode.title;
      this.status = 'Marked as played';
    } catch (error) {
      hilog.error(0x0000, TAG, 'played persistence failed: %{public}s', String(error));
      this.status = 'Unable to save played state';
    }
    this.loading = false;
  }

  private async applyPlayedFilter(): Promise<void> {
    this.loading = true;
    try {
      const state = this.snapshot();
      state.playedOnly = true;
      await writeLifecycleState(this.context(), state);
      this.playedOnly = true;
      this.filterOpen = false;
      this.status = 'Played filter active';
    } catch (error) {
      hilog.error(0x0000, TAG, 'filter persistence failed: %{public}s', String(error));
      this.status = 'Unable to save played filter';
    }
    this.loading = false;
  }

  private async deleteSubscription(): Promise<void> {
    this.loading = true;
    try {
      await removeDownloadedAudio(this.context());
      await writeLifecycleState(this.context(), emptyLifecycleState());
      this.subscribed = false;
      this.downloadedTitle = '';
      this.actualDurationMs = 0;
      this.playedTitle = '';
      this.playedOnly = false;
      this.loaded = false;
      this.selectedTitle = '';
      this.episodes = [];
      this.feedTitle = '';
      this.feedAuthor = '';
      this.feedDescription = '';
      this.confirmDelete = false;
      this.deleteOpen = false;
      this.status = '';
      await router.replaceUrl({ url: 'pages/MainSubscriptionsPage' });
    } catch (error) {
      hilog.error(0x0000, TAG, 'delete persistence failed: %{public}s', String(error));
      this.status = 'Unable to delete subscription';
    }
    this.loading = false;
  }

  private formatActualDuration(milliseconds: number): string {
    const totalSeconds = Math.round(milliseconds / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`;
  }

  @Builder
  private Toolbar() {
    Row() {
      Button('Back')
        .backgroundColor(Color.Transparent)
        .fontColor($r('app.color.on_surface'))
        .onClick(() => router.back());
      Text(this.selectedTitle.length > 0 ? this.selectedTitle : 'Add podcast by RSS address')
        .fontSize(19)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(1);
      if (this.subscribed && this.selectedTitle.length === 0) {
        Button('Filter')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .enabled(!this.loading)
          .onClick(() => { this.filterOpen = true; });
        Button('More options')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .enabled(!this.loading)
          .onClick(() => { this.deleteOpen = true; });
      }
    }
    .width('100%')
    .height(58)
    .padding({ left: 4, right: 4 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.surface'));
  }

  @Builder
  private FeedEntry() {
    Column({ space: 12 }) {
      Text('RSS address').fontSize(16).fontWeight(FontWeight.Medium).width('100%');
      TextInput({ placeholder: 'https://example.org/feed.xml', text: this.feedUrl })
        .accessibilityText('RSS address')
        .enabled(!this.loading)
        .onChange((value: string) => { this.feedUrl = value; });
      Button(this.loading ? 'Loading feed' : 'Open feed')
        .width('100%')
        .enabled(!this.loading)
        .onClick(() => this.loadFeed());
      if (this.status.length > 0) {
        Text(this.status).fontColor('#B3261E').width('100%');
      }
    }
    .padding(20)
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder
  private EpisodeRow(episode: EpisodeData) {
    Column({ space: 4 }) {
      Text(episode.title).fontSize(16).fontWeight(FontWeight.Medium).width('100%');
      Text(episode.date).fontSize(13).fontColor('#666666').width('100%');
      Text(episode.declaredDuration).fontSize(13).fontColor('#666666').width('100%');
      if (episode.title === this.playedTitle) {
        Text('Played').fontSize(13).fontColor($r('app.color.primary')).width('100%');
      }
    }
    .accessibilityText(`${episode.title}${episode.title === this.playedTitle ? '. Played' : ''}`)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .onClick(() => { this.selectedTitle = episode.title; });
  }

  @Builder
  private Feed() {
    Column() {
      Scroll() {
        Column({ space: 8 }) {
          Text(this.feedTitle).fontSize(24).fontWeight(FontWeight.Bold).width('100%');
          Text(this.feedAuthor).fontSize(15).fontColor('#666666').width('100%');
          Text(this.feedDescription).fontSize(14).width('100%');
          if (!this.subscribed) {
            Button(this.loading ? 'Saving subscription' : 'Subscribe')
              .width('100%')
              .enabled(!this.loading)
              .onClick(() => this.subscribe());
          } else {
            Text('Subscribed').fontColor($r('app.color.primary')).width('100%');
          }
          if (this.playedOnly) {
            Text('Played filter').fontWeight(FontWeight.Medium).width('100%');
            ForEach(this.episodes.filter((episode: EpisodeData) => episode.title === this.playedTitle),
              (episode: EpisodeData) => {
                this.EpisodeRow(episode);
              }, (episode: EpisodeData) => `${episode.title}|played`);
            if (this.episodes.every((episode: EpisodeData) => episode.title !== this.playedTitle)) {
              Text('No episodes').width('100%');
            }
          } else {
            ForEach(this.episodes, (episode: EpisodeData) => {
              this.EpisodeRow(episode);
            }, (episode: EpisodeData) => `${episode.title}|${this.playedTitle}`);
          }
        }
        .padding(16)
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .width('100%');
      if (this.status.length > 0) {
        Text(this.status).fontSize(13).padding(8).width('100%').textAlign(TextAlign.Center);
      }
    }
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  private EpisodeDetail() {
    Scroll() {
      if (this.selectedEpisode()) {
        Column({ space: 14 }) {
          Text(this.feedTitle).fontSize(14).fontColor('#666666').width('100%');
          Text(this.selectedEpisode()!.title).fontSize(25).fontWeight(FontWeight.Bold).width('100%');
          Text(this.selectedEpisode()!.date).width('100%');
          Text(this.downloadedTitle === this.selectedTitle ?
            this.formatActualDuration(this.actualDurationMs) : this.selectedEpisode()!.declaredDuration).width('100%');
          Text(this.selectedEpisode()!.description).fontSize(15).width('100%');
          Row({ space: 12 }) {
            if (this.downloadedTitle === this.selectedTitle) {
              Button('Play');
              Button('Delete');
            } else {
              Button('Stream');
              Button(this.loading ? 'Downloading' : 'Download')
                .enabled(!this.loading)
                .onClick(() => this.downloadSelected());
            }
          }
          .width('100%');
          Button(this.playedTitle === this.selectedTitle ? 'Mark as unplayed' : 'Mark as played')
            .width('100%')
            .enabled(!this.loading)
            .onClick(() => this.markPlayed());
          Button('Back to feed').width('100%').onClick(() => { this.selectedTitle = ''; });
          if (this.status.length > 0) {
            Text(this.status).fontSize(13).width('100%').textAlign(TextAlign.Center);
          }
        }
        .padding(20)
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
    }
    .layoutWeight(1)
    .width('100%');
  }

  @Builder
  private FilterSheet() {
    Column({ space: 12 }) {
      Text('Filter episodes').fontSize(20).fontWeight(FontWeight.Bold).width('100%');
      Text('Played').fontSize(17).padding(12).width('100%').onClick(() => this.applyPlayedFilter());
      Button('Cancel').width('100%').onClick(() => { this.filterOpen = false; });
    }
    .padding(20)
    .width('92%')
    .backgroundColor(Color.White)
    .borderRadius(16);
  }

  @Builder
  private DeleteSheet() {
    Column({ space: 10 }) {
      Text(this.feedTitle).fontSize(20).fontWeight(FontWeight.Bold).width('100%');
      Text('Delete / archive').fontSize(17).width('100%');
      Text('Delete removes the subscription, episodes, downloads, and playback history.').fontSize(14).width('100%');
      Text('Archive removes the subscription but keeps downloaded episodes.').fontSize(14).width('100%');
      Button('Cancel').width('100%').onClick(() => { this.confirmDelete = false; this.deleteOpen = false; });
      Button('Archive').width('100%');
      Button('Delete').width('100%').onClick(() => { this.confirmDelete = true; });
      if (this.confirmDelete) {
        Text('Delete subscription?').fontSize(18).fontWeight(FontWeight.Bold).width('100%');
        Text('This cannot be undone.').width('100%');
        Button(this.loading ? 'Deleting' : 'Confirm Delete')
          .width('100%')
          .enabled(!this.loading)
          .onClick(() => this.deleteSubscription());
      }
    }
    .padding(20)
    .width('92%')
    .backgroundColor(Color.White)
    .borderRadius(16);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.Toolbar();
        if (!this.loaded) {
          this.FeedEntry();
        } else if (this.selectedTitle.length > 0) {
          this.EpisodeDetail();
        } else {
          this.Feed();
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'));

      if (this.filterOpen) {
        Column() { this.FilterSheet(); }
          .width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .backgroundColor('#66000000');
      }
      if (this.deleteOpen) {
        Column() { this.DeleteSheet(); }
          .width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .backgroundColor('#66000000');
      }
    }
    .width('100%')
    .height('100%');
  }
}
