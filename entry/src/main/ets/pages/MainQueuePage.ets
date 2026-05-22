// ====================================================================
// Page: MainQueuePage
// App: AntennaPod
// Android baseline screenshot:
//   - D:/OH-Appforge/_doc_screenshots_v2/AntennaPod/L1_2_queue.png
// Android view tree:
//   - D:/OH-Appforge/_doc_screenshots_v2/AntennaPod/L1_2_queue.xml
// Layout contract:
//   - Cyan toolbar "Queue" title (top-left) + 🔍 search + ⋮ overflow (top-right)
//   - Info bar "N episodes • Time left: X minutes" below toolbar
//   - Vertical RecyclerView of episode rows:
//       drag-handle (≡) | square cover placeholder with feed-name text |
//       date + episode title column | ✓ mark-as-read button on the right
//   - Bottom navigation: Home / Queue / Inbox / Subscriptions / More
// Status: REFRESHED in Batch B v2 (was using $r resource refs that may not
//         exist in build context; converted to literal colors + Text glyphs).
//         Expanded mock data to 4 episodes per Batch B brief.
// TODO Phase C: enable List.onMove((from, to) => ...) for drag-reorder.
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'MainQueuePage';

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

// Material-ish AntennaPod palette (extracted from baseline screenshot)
const COLOR_PRIMARY: string = '#03A9F4';
const COLOR_SURFACE: string = '#F7F2FA';      // very pale lilac background
const COLOR_ON_SURFACE: string = '#1F1F1F';
const COLOR_OUTLINE: string = '#9AA0A6';
const COLOR_DIVIDER: string = '#E0E0E0';
const COLOR_COVER_BG: string = '#E8EAED';

@Observed
class QueueEpisodeItem {
  episodeTitle: string = '';
  feedTitle: string = '';
  dateShort: string = '';
  dateLong: string = '';
  duration: string = '';

  constructor(episodeTitle: string, feedTitle: string, dateShort: string,
              dateLong: string, duration: string) {
    this.episodeTitle = episodeTitle;
    this.feedTitle = feedTitle;
    this.dateShort = dateShort;
    this.dateLong = dateLong;
    this.duration = duration;
  }
}

@Entry
@Component
struct MainQueuePage {
  @State private episodes: QueueEpisodeItem[] = [];

  aboutToAppear(): void {
    this.loadEpisodes();
  }

  private async loadEpisodes(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<EpisodesFile>(this, 'mock_episodes.json');
      this.episodes = data.episodes.map((e: EpisodeRaw): QueueEpisodeItem =>
        new QueueEpisodeItem(e.episodeTitle, e.feedTitle, e.dateShort, e.dateLong, e.duration));
      hilog.info(0x0000, TAG, 'loaded %{public}d episodes from rawfile', this.episodes.length);
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.episodes = [];
    }
  }

  private totalMinutes(): number {
    let mins: number = 0;
    for (let i: number = 0; i < this.episodes.length; i++) {
      const m = parseInt(this.episodes[i].duration, 10);
      if (!isNaN(m)) { mins += m; }
    }
    return mins;
  }

  private get infoBarText(): string {
    return `${this.episodes.length} episodes • Time left: ${this.totalMinutes()} minutes`;
  }

  private onSearchClick(): void {
    hilog.warn(0x0000, TAG, 'TODO open search');
  }

  private onMoreOptionsClick(): void {
    hilog.warn(0x0000, TAG, 'TODO open overflow menu');
  }

  private onMarkAsReadClick(index: number): void {
    hilog.info(0x0000, TAG, 'mark as read tapped index=%{public}d', index);
  }

  private onEpisodeClick(index: number): void {
    hilog.info(0x0000, TAG, 'queue episode tapped index=%{public}d', index);
  }

  private onBottomNavClick(tab: string): void {
    hilog.warn(0x0000, TAG, 'TODO switch tab to %{public}s', tab);
  }

  @Builder
  TopToolbar() {
    Row() {
      Text('Queue')
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .layoutWeight(1)
        .padding({ left: 16 });

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('🔍').fontSize(18).fontColor('#FFFFFF');
      }
      .id('action_search')
      .accessibilityText('Search')
      .backgroundColor(Color.Transparent)
      .width(48).height(48)
      .onClick(() => this.onSearchClick());

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('⋮').fontSize(22).fontColor('#FFFFFF').fontWeight(FontWeight.Bold);
      }
      .accessibilityText('More options')
      .backgroundColor(Color.Transparent)
      .width(48).height(48)
      .margin({ right: 8 })
      .onClick(() => this.onMoreOptionsClick());
    }
    .id('toolbar')
    .width('100%')
    .height(64)
    .alignItems(VerticalAlign.Center)
    .backgroundColor(COLOR_PRIMARY);
  }

  @Builder
  InfoBar() {
    Row() {
      Text(this.infoBarText)
        .fontSize(13)
        .fontColor(COLOR_OUTLINE)
        .padding({ left: 16, right: 16 });
    }
    .id('info_bar')
    .width('100%')
    .height(36)
    .alignItems(VerticalAlign.Center)
    .backgroundColor(COLOR_SURFACE);
  }

  @Builder
  BottomNavigation() {
    Row() {
      BottomNavTab({ idShort: 'bottom_navigation_home',
                     label: 'Home', selected: false,
                     onTabTap: () => this.onBottomNavClick('Home') });
      BottomNavTab({ idShort: 'bottom_navigation_queue',
                     label: 'Queue', selected: true,
                     onTabTap: () => this.onBottomNavClick('Queue') });
      BottomNavTab({ idShort: 'bottom_navigation_inbox',
                     label: 'Inbox', selected: false,
                     onTabTap: () => this.onBottomNavClick('Inbox') });
      BottomNavTab({ idShort: 'bottom_navigation_subscriptions',
                     label: 'Subscriptions', selected: false,
                     onTabTap: () => this.onBottomNavClick('Subscriptions') });
      BottomNavTab({ idShort: 'bottom_navigation_more',
                     label: 'More', selected: false,
                     onTabTap: () => this.onBottomNavClick('More') });
    }
    .width('100%')
    .height(64)
    .backgroundColor('#FFFFFF')
    .border({ width: { top: 0.5 }, color: COLOR_DIVIDER });
  }

  build() {
    Column() {
      this.TopToolbar();
      this.InfoBar();

      List() {
        ForEach(this.episodes, (item: QueueEpisodeItem, index: number) => {
          ListItem() {
            QueueEpisodeRow({
              item: item,
              rowIndex: index,
              onRowTap: (i: number) => this.onEpisodeClick(i),
              onMarkAsReadTap: (i: number) => this.onMarkAsReadClick(i)
            });
          }
        }, (item: QueueEpisodeItem, index: number) => `${index}-${item.episodeTitle}`);
      }
      .id('recyclerView')
      .layoutWeight(1)
      .width('100%')
      .divider({ strokeWidth: 0.5, color: COLOR_DIVIDER });

      this.BottomNavigation();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLOR_SURFACE);
  }
}

@Component
struct QueueEpisodeRow {
  @ObjectLink item: QueueEpisodeItem;
  @Prop rowIndex: number;
  onRowTap: (i: number) => void = () => {};
  onMarkAsReadTap: (i: number) => void = () => {};

  build() {
    Row() {
      // Drag handle (≡)
      Text('≡')
        .fontSize(20)
        .fontColor(COLOR_OUTLINE)
        .width(28)
        .textAlign(TextAlign.Center)
        .margin({ left: 4, right: 4 });

      // Cover-art placeholder square showing feed title text
      Stack() {
        Text(this.item.feedTitle)
          .fontSize(11)
          .fontColor(COLOR_ON_SURFACE)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Center)
          .padding(4);
      }
      .width(72).height(72)
      .margin({ left: 4, right: 16 })
      .backgroundColor(COLOR_COVER_BG)
      .borderRadius(4);

      // Date + title column
      Column({ space: 4 }) {
        Text(this.item.dateShort)
          .fontSize(12)
          .fontColor(COLOR_OUTLINE);

        Text(this.item.episodeTitle)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(COLOR_ON_SURFACE)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Text(this.item.duration)
          .fontSize(11)
          .fontColor(COLOR_OUTLINE);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ right: 12 });

      // ✓ Mark as read
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('✓')
          .fontSize(20)
          .fontColor(COLOR_ON_SURFACE)
          .fontWeight(FontWeight.Bold);
      }
      .id('secondaryActionButton')
      .accessibilityText('Mark as read')
      .backgroundColor(Color.Transparent)
      .width(44).height(44)
      .margin({ right: 8 })
      .onClick(() => this.onMarkAsReadTap(this.rowIndex));
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
    .onClick(() => this.onRowTap(this.rowIndex));
  }
}

@Component
struct BottomNavTab {
  @Prop idShort: string;
  @Prop label: string;
  @Prop selected: boolean;
  onTabTap: () => void = () => {};

  build() {
    Column({ space: 2 }) {
      Text(this.label)
        .fontSize(12)
        .fontColor(this.selected ? COLOR_PRIMARY : COLOR_ON_SURFACE)
        .fontWeight(this.selected ? FontWeight.Medium : FontWeight.Regular);
    }
    .id(this.idShort)
    .accessibilityText(this.label)
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onTabTap());
  }
}
