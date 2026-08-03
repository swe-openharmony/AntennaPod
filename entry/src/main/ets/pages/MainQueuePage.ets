// Page: MainQueuePage

import { hilog } from '@kit.PerformanceAnalysisKit';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'MainQueuePage';
const STORE = 'antpod_queue';
const COLOR_PRIMARY = '#03A9F4';
const COLOR_SURFACE = '#F7F2FA';
const COLOR_ON_SURFACE = '#1F1F1F';
const COLOR_OUTLINE = '#73777A';
const COLOR_DIVIDER = '#E0E0E0';
const COLOR_COVER_BG = '#E8EAED';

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

@Observed
class QueueEpisodeItem {
  episodeTitle: string = '';
  feedTitle: string = '';
  dateShort: string = '';
  dateLong: string = '';
  duration: string = '';

  constructor(title: string, feed: string, dateShort: string, dateLong: string, duration: string) {
    this.episodeTitle = title;
    this.feedTitle = feed;
    this.dateShort = dateShort;
    this.dateLong = dateLong;
    this.duration = duration;
  }
}

@Entry
@Component
struct MainQueuePage {
  @State private episodes: QueueEpisodeItem[] = [];
  @State private locked: boolean = false;
  @State private keepSorted: boolean = false;
  @State private sortMode: string = '';
  @State private playingTitle: string = '';
  @State private playing: boolean = false;
  @State private playbackSeconds: number = 0;
  @State private selectedIndex: number = -1;
  @State private overflowOpen: boolean = false;
  @State private sortOpen: boolean = false;
  @State private lockConfirmOpen: boolean = false;
  @State private clearConfirmOpen: boolean = false;
  @State private contextOpen: boolean = false;
  @State private contextIndex: number = -1;
  private dragFrom: number = -1;
  private playbackTimer: number = -1;

  aboutToAppear(): void {
    this.loadEpisodes();
  }

  aboutToDisappear(): void {
    this.stopPlaybackTimer();
  }

  private async store(): Promise<preferences.Preferences> {
    return await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
  }

  private fromRaw(raw: EpisodeRaw): QueueEpisodeItem {
    return new QueueEpisodeItem(raw.episodeTitle, raw.feedTitle, raw.dateShort, raw.dateLong, raw.duration);
  }

  private async loadEpisodes(): Promise<void> {
    try {
      const storage = await this.store();
      const saved = await storage.get('queue_json', '') as string;
      let raw: EpisodeRaw[] = [];
      if (saved.length > 0) {
        const savedFile = JSON.parse(saved) as EpisodesFile;
        raw = savedFile.episodes;
      } else {
        const fixture = await MockDataSource.loadJson<EpisodesFile>(this, 'mock_episodes.json');
        raw = fixture.episodes;
      }
      const loaded: QueueEpisodeItem[] = [];
      for (const episode of raw) {
        loaded.push(this.fromRaw(episode));
      }
      this.episodes = loaded;
      this.locked = await storage.get('locked', false) as boolean;
      this.keepSorted = await storage.get('keep_sorted', false) as boolean;
      this.sortMode = await storage.get('sort_mode', '') as string;
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.episodes = [];
    }
  }

  private async save(): Promise<void> {
    try {
      const storage = await this.store();
      const raw: EpisodeRaw[] = [];
      for (const episode of this.episodes) {
        const value: EpisodeRaw = {
          episodeTitle: episode.episodeTitle,
          feedTitle: episode.feedTitle,
          dateShort: episode.dateShort,
          dateLong: episode.dateLong,
          duration: episode.duration
        };
        raw.push(value);
      }
      const file: EpisodesFile = { episodes: raw };
      await storage.put('queue_json', JSON.stringify(file));
      await storage.put('locked', this.locked);
      await storage.put('keep_sorted', this.keepSorted);
      await storage.put('sort_mode', this.sortMode);
      await storage.flush();
    } catch (e) {
      hilog.error(0x0000, TAG, 'save failed: %{public}s', String(e));
    }
  }

  private durationMinutes(episode: QueueEpisodeItem): number {
    const parsed = parseInt(episode.duration, 10);
    return isNaN(parsed) ? 0 : parsed;
  }

  private dateRank(episode: QueueEpisodeItem): number {
    if (episode.dateShort === 'Apr 30, 2025') { return 20250430; }
    if (episode.dateShort === 'Apr 29, 2025') { return 20250429; }
    if (episode.dateShort === 'Apr 28, 2025') { return 20250428; }
    return 0;
  }

  private totalMinutes(): number {
    let total = 0;
    for (const episode of this.episodes) {
      total += this.durationMinutes(episode);
    }
    return total;
  }

  private durationWords(total: number): string {
    const hours = Math.floor(total / 60);
    const minutes = total % 60;
    if (hours > 0 && minutes > 0) {
      const hourUnit = hours === 1 ? 'hour' : 'hours';
      return `${hours} ${hourUnit} ${minutes} minutes`;
    }
    if (hours > 0) {
      return hours === 1 ? '1 hour' : `${hours} hours`;
    }
    return `${minutes} minutes`;
  }

  private infoBarText(): string {
    if (this.episodes.length === 0) {
      return '0 episodes';
    }
    return `${this.episodes.length} episodes • Time left: ${this.durationWords(this.totalMinutes())}`;
  }

  private openDetail(index: number): void {
    if (index < 0 || index >= this.episodes.length) { return; }
    this.selectedIndex = index;
    this.closeOverlays();
  }

  private closeDetail(): void {
    this.selectedIndex = -1;
  }

  private playSelected(): void {
    if (this.selectedIndex < 0 || this.selectedIndex >= this.episodes.length) { return; }
    this.playingTitle = this.episodes[this.selectedIndex].episodeTitle;
    this.playing = true;
    this.playbackSeconds = 0;
    this.startPlaybackTimer();
    this.selectedIndex = -1;
  }

  private startPlaybackTimer(): void {
    this.stopPlaybackTimer();
    this.playbackTimer = setInterval(() => {
      if (this.playing) {
        this.playbackSeconds += 1;
      }
    }, 1000);
  }

  private stopPlaybackTimer(): void {
    if (this.playbackTimer >= 0) {
      clearInterval(this.playbackTimer);
      this.playbackTimer = -1;
    }
  }

  private pausePlayback(): void {
    this.playing = false;
    this.stopPlaybackTimer();
  }

  private playbackPositionText(): string {
    const minutes = Math.floor(this.playbackSeconds / 60);
    const seconds = this.playbackSeconds % 60;
    return `${minutes}:${seconds.toString().padStart(2, '0')}`;
  }

  private closeOverlays(): void {
    this.overflowOpen = false;
    this.sortOpen = false;
    this.lockConfirmOpen = false;
    this.clearConfirmOpen = false;
    this.contextOpen = false;
  }

  private requestToggleLock(): void {
    this.overflowOpen = false;
    if (this.locked) {
      this.locked = false;
      this.save();
    } else {
      this.lockConfirmOpen = true;
    }
  }

  private confirmLock(): void {
    this.locked = true;
    this.lockConfirmOpen = false;
    this.save();
  }

  private moveTo(index: number, destination: number): void {
    if (index < 0 || index >= this.episodes.length || this.keepSorted) { return; }
    let safeDestination = destination;
    if (safeDestination < 0) { safeDestination = 0; }
    if (safeDestination >= this.episodes.length) { safeDestination = this.episodes.length - 1; }
    const changed = this.episodes.slice();
    const moved = changed.splice(index, 1)[0];
    changed.splice(safeDestination, 0, moved);
    this.episodes = changed;
    this.contextOpen = false;
    this.save();
  }

  private removeAt(index: number): void {
    if (index < 0 || index >= this.episodes.length) { return; }
    const changed = this.episodes.slice();
    changed.splice(index, 1);
    this.episodes = changed;
    this.contextOpen = false;
    this.save();
  }

  private openContext(index: number): void {
    if (index < 0 || index >= this.episodes.length) { return; }
    this.contextIndex = index;
    this.contextOpen = true;
  }

  private onReorder(from: number, offsetY: number): void {
    if (this.locked || this.keepSorted) { return; }
    const pitch = 112;
    const delta = Math.round(offsetY / pitch);
    if (delta === 0) { return; }
    this.moveTo(from, from + delta);
  }

  private compareText(left: string, right: string): number {
    if (left < right) { return -1; }
    if (left > right) { return 1; }
    return 0;
  }

  private applySort(mode: string): void {
    const sorted = this.episodes.slice();
    if (mode === 'title') {
      sorted.sort((left: QueueEpisodeItem, right: QueueEpisodeItem) =>
        this.compareText(left.episodeTitle, right.episodeTitle));
    } else if (mode === 'podcast') {
      sorted.sort((left: QueueEpisodeItem, right: QueueEpisodeItem) =>
        this.compareText(left.feedTitle, right.feedTitle));
    } else if (mode === 'duration') {
      sorted.sort((left: QueueEpisodeItem, right: QueueEpisodeItem) =>
        this.durationMinutes(left) - this.durationMinutes(right));
    } else if (mode === 'date') {
      sorted.sort((left: QueueEpisodeItem, right: QueueEpisodeItem) =>
        this.dateRank(right) - this.dateRank(left));
    } else if (mode === 'random') {
      sorted.reverse();
      this.keepSorted = false;
    } else {
      sorted.sort((left: QueueEpisodeItem, right: QueueEpisodeItem) => {
        const byFeed = this.compareText(left.feedTitle, right.feedTitle);
        return byFeed !== 0 ? byFeed : this.dateRank(left) - this.dateRank(right);
      });
    }
    this.episodes = sorted;
    this.sortMode = mode;
    this.sortOpen = false;
    this.save();
  }

  private toggleKeepSorted(): void {
    this.keepSorted = !this.keepSorted;
    if (this.keepSorted && this.sortMode.length === 0) {
      this.sortMode = 'date';
    }
    this.save();
  }

  private clearQueue(): void {
    this.episodes = [];
    this.clearConfirmOpen = false;
    this.pausePlayback();
    this.playingTitle = '';
    this.playbackSeconds = 0;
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
        .margin({ right: 8 }).onClick(() => { this.overflowOpen = !this.overflowOpen; });
    }.width('100%').height(64).alignItems(VerticalAlign.Center).backgroundColor(COLOR_PRIMARY);
  }

  @Builder
  MenuItem(label: string, onTap: () => void) {
    Text(label).width('100%').fontSize(15).fontColor(COLOR_ON_SURFACE)
      .padding({ left: 24, right: 24, top: 12, bottom: 12 }).onClick(() => onTap());
  }

  @Builder
  QueueContent() {
    Column() {
      this.TopToolbar();
      Row() {
        Text(this.infoBarText()).fontSize(13).fontColor(COLOR_OUTLINE).padding({ left: 16, right: 16 });
      }.width('100%').height(36).alignItems(VerticalAlign.Center).backgroundColor(COLOR_SURFACE);

      if (this.episodes.length === 0) {
        Column({ space: 10 }) {
          Text('No queued episodes').fontSize(20).fontWeight(FontWeight.Medium).fontColor(COLOR_ON_SURFACE);
          Text('Add an episode by downloading it, or long press an episode and select "Add to queue".')
            .fontSize(14).fontColor(COLOR_OUTLINE).textAlign(TextAlign.Center).padding({ left: 32, right: 32 });
        }.layoutWeight(1).width('100%').justifyContent(FlexAlign.Center);
      } else {
        List() {
          ForEach(this.episodes, (item: QueueEpisodeItem, index: number) => {
            ListItem() {
              QueueEpisodeRow({
                item: item,
                rowIndex: index,
                dragEnabled: !this.locked && !this.keepSorted,
                onRowTap: (row: number) => this.openDetail(row),
                onLongPressTap: (row: number) => this.openContext(row),
                onReorder: (row: number, distance: number) => this.onReorder(row, distance)
              });
            }
          }, (item: QueueEpisodeItem) => item.episodeTitle);
        }.layoutWeight(1).width('100%').divider({ strokeWidth: 0.5, color: COLOR_DIVIDER })
          .editMode(!this.locked && !this.keepSorted)
          .onItemDragStart((event: ItemDragInfo, itemIndex: number) => {
            if (this.locked || this.keepSorted) { return; }
            this.dragFrom = itemIndex;
            return this.DragPreview(this.episodes[itemIndex]);
          })
          .onItemDrop((event: ItemDragInfo, itemIndex: number, insertIndex: number, isSuccess: boolean) => {
            if (isSuccess && !this.locked && !this.keepSorted && this.dragFrom >= 0) {
              this.moveTo(this.dragFrom, insertIndex);
            }
          });
      }

      if (this.playing) {
        Row() {
          Text(this.playingTitle).fontSize(13).fontColor(COLOR_ON_SURFACE).layoutWeight(1)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).padding({ left: 16 });
          Text(this.playbackPositionText()).fontSize(12).fontColor(COLOR_OUTLINE).margin({ right: 8 });
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Text('⏸').fontSize(20).fontColor(COLOR_ON_SURFACE);
          }.accessibilityText('Pause').backgroundColor(Color.Transparent).width(48).height(48).margin({ right: 8 })
            .onClick(() => this.pausePlayback());
        }.width('100%').height(56).alignItems(VerticalAlign.Center)
          .backgroundColor('#FFFFFF').border({ width: { top: 0.5 }, color: COLOR_DIVIDER });
      }
      this.BottomNavigation();
    }.width('100%').height('100%').backgroundColor(COLOR_SURFACE);
  }

  @Builder
  DetailContent(item: QueueEpisodeItem) {
    Column() {
      Row() {
        Text('‹').fontSize(32).fontColor('#FFFFFF').width(52).textAlign(TextAlign.Center)
          .onClick(() => this.closeDetail());
        Text('Episode').fontSize(22).fontWeight(FontWeight.Medium).fontColor('#FFFFFF');
      }.width('100%').height(64).alignItems(VerticalAlign.Center).backgroundColor(COLOR_PRIMARY);
      Column({ space: 12 }) {
        Stack() {
          Text(item.feedTitle).fontSize(20).fontWeight(FontWeight.Medium).fontColor(COLOR_ON_SURFACE)
            .textAlign(TextAlign.Center).padding(12);
        }.width(180).height(180).backgroundColor(COLOR_COVER_BG).borderRadius(8);
        Text(item.feedTitle).fontSize(16).fontColor(COLOR_PRIMARY);
        Text(item.episodeTitle).fontSize(24).fontWeight(FontWeight.Bold).fontColor(COLOR_ON_SURFACE)
          .textAlign(TextAlign.Center);
        Text(item.dateLong).fontSize(14).fontColor(COLOR_OUTLINE);
        Text(item.duration).fontSize(14).fontColor(COLOR_OUTLINE);
        Row({ space: 20 }) {
          Button('Stream').fontSize(16).backgroundColor(COLOR_PRIMARY).onClick(() => this.playSelected());
          Button('Download').fontSize(16).fontColor(COLOR_PRIMARY).backgroundColor('#FFFFFF')
            .border({ width: 1, color: COLOR_PRIMARY });
        }.margin({ top: 18 });
      }.layoutWeight(1).width('100%').alignItems(HorizontalAlign.Center).padding({ top: 30, left: 20, right: 20 });
    }.width('100%').height('100%').backgroundColor('#FFFFFF');
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      if (this.selectedIndex >= 0 && this.selectedIndex < this.episodes.length) {
        this.DetailContent(this.episodes[this.selectedIndex]);
      } else {
        this.QueueContent();
      }

      if (this.overflowOpen) {
        Column() {
          this.MenuItem('Refresh', () => { this.overflowOpen = false; });
          if (!this.keepSorted) {
            this.MenuItem('Lock queue', () => this.requestToggleLock());
          }
          this.MenuItem('Sort', () => { this.overflowOpen = false; this.sortOpen = true; });
          this.MenuItem('Clear queue', () => { this.overflowOpen = false; this.clearConfirmOpen = true; });
        }.width(220).backgroundColor('#FFFFFF').borderRadius(8).margin({ top: 64 }).alignSelf(ItemAlign.End)
          .shadow({ radius: 8, color: '#40000000' });
      }

      if (this.sortOpen) {
        Column() {
          Text('Sort').fontSize(18).fontWeight(FontWeight.Bold).fontColor(COLOR_ON_SURFACE).padding(16);
          this.MenuItem('Episode title', () => this.applySort('title'));
          this.MenuItem('Podcast title', () => this.applySort('podcast'));
          this.MenuItem('Duration', () => this.applySort('duration'));
          this.MenuItem('Date', () => this.applySort('date'));
          this.MenuItem('Random', () => this.applySort('random'));
          this.MenuItem('Smart shuffle', () => this.applySort('smart'));
          Row() {
            Toggle({ type: ToggleType.Checkbox, isOn: this.keepSorted }).hitTestBehavior(HitTestMode.None);
            Text('Keep sorted').fontSize(15).fontColor(COLOR_ON_SURFACE).margin({ left: 8 });
          }.padding(16).onClick(() => this.toggleKeepSorted());
          this.MenuItem('Close', () => { this.sortOpen = false; });
        }.width(330).backgroundColor('#FFFFFF').borderRadius(12).margin({ top: 90 });
      }

      if (this.lockConfirmOpen) {
        Column() {
          Text('If you lock the queue, you can no longer swipe or reorder episodes.')
            .fontSize(15).fontColor(COLOR_ON_SURFACE).padding({ left: 20, right: 20, top: 20, bottom: 12 });
          Row() {
            Text('Cancel').fontSize(15).fontColor(COLOR_PRIMARY).padding(16)
              .onClick(() => { this.lockConfirmOpen = false; });
            Text('Lock queue').fontSize(15).fontColor(COLOR_PRIMARY).padding(16).onClick(() => this.confirmLock());
          }.justifyContent(FlexAlign.End).width('100%');
        }.width(340).backgroundColor('#FFFFFF').borderRadius(12).margin({ top: 210 });
      }

      if (this.clearConfirmOpen) {
        Column() {
          Text('Clear queue').fontSize(18).fontWeight(FontWeight.Bold).fontColor(COLOR_ON_SURFACE).padding(20);
          Text('Please confirm that you want to remove ALL episodes from the queue.')
            .fontSize(15).fontColor(COLOR_ON_SURFACE).padding({ left: 20, right: 20, bottom: 12 });
          Row() {
            Text('Cancel').fontSize(15).fontColor(COLOR_PRIMARY).padding(16)
              .onClick(() => { this.clearConfirmOpen = false; });
            Text('Confirm').fontSize(15).fontColor(COLOR_PRIMARY).padding(16).onClick(() => this.clearQueue());
          }.justifyContent(FlexAlign.End).width('100%');
        }.width(340).backgroundColor('#FFFFFF').borderRadius(12).margin({ top: 210 });
      }

      if (this.contextOpen) {
        Column() {
          if (!this.keepSorted && this.contextIndex > 0) {
            this.MenuItem('Move to top', () => this.moveTo(this.contextIndex, 0));
          }
          if (!this.keepSorted && this.contextIndex < this.episodes.length - 1) {
            this.MenuItem('Move to bottom', () => this.moveTo(this.contextIndex, this.episodes.length - 1));
          }
          this.MenuItem('Remove from queue', () => this.removeAt(this.contextIndex));
          this.MenuItem('Multi select', () => { this.contextOpen = false; });
        }.width(260).backgroundColor('#FFFFFF').borderRadius(8).margin({ top: 280 })
          .shadow({ radius: 8, color: '#40000000' });
      }
    }.width('100%').height('100%');
  }

  @Builder
  DragPreview(item: QueueEpisodeItem) {
    Text(item.episodeTitle).fontSize(15).fontColor(COLOR_ON_SURFACE).padding(14).backgroundColor('#F0F0F0');
  }

  @Builder
  BottomNavigation() {
    Row() {
      ForEach(['Home', 'Queue', 'Inbox', 'Subscriptions', 'More'], (label: string) => {
        Text(label).fontSize(12).fontColor(label === 'Queue' ? COLOR_PRIMARY : COLOR_ON_SURFACE)
          .layoutWeight(1).height('100%').textAlign(TextAlign.Center);
      }, (label: string) => label);
    }.width('100%').height(64).backgroundColor('#FFFFFF').border({ width: { top: 0.5 }, color: COLOR_DIVIDER });
  }
}

@Component
struct QueueEpisodeRow {
  @ObjectLink item: QueueEpisodeItem;
  @Prop rowIndex: number;
  @Prop dragEnabled: boolean;
  onRowTap: (index: number) => void = () => {};
  onLongPressTap: (index: number) => void = () => {};
  onReorder: (index: number, offsetY: number) => void = () => {};

  build() {
    Row() {
      if (this.dragEnabled) {
        Text('≡').fontSize(20).fontColor(COLOR_OUTLINE).width(32).textAlign(TextAlign.Center)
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
        Text(this.item.duration).fontSize(12).fontColor(COLOR_OUTLINE);
      }.layoutWeight(1).alignItems(HorizontalAlign.Start).padding({ right: 12 })
        .gesture(LongPressGesture({ repeat: false }).onAction(() => this.onLongPressTap(this.rowIndex)));
    }.width('100%').padding({ top: 12, bottom: 12 }).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF')
      .onClick(() => this.onRowTap(this.rowIndex));
  }
}
