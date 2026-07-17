import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'MainEpisodesPage';

@Observed
class EpisodeItem {
  episodeTitle: string = '';
  feedTitle: string = '';
  dateShort: string = '';
  dateLong: string = '';
  inQueue: boolean = false;

  constructor(episodeTitle: string, feedTitle: string, dateShort: string, dateLong: string, inQueue: boolean) {
    this.episodeTitle = episodeTitle;
    this.feedTitle = feedTitle;
    this.dateShort = dateShort;
    this.dateLong = dateLong;
    this.inQueue = inQueue;
  }
}

@Entry
@Component
struct MainEpisodesPage {
  @State private episodes: EpisodeItem[] = [
    new EpisodeItem('Today: Election Update', 'The Daily', 'Apr 30, 2025', 'April 30, 2025', true),
    new EpisodeItem('Apple WWDC Recap', 'Tech Weekly', 'Apr 30, 2025', 'April 30, 2025', false),
    new EpisodeItem('Black Holes Explained', 'Science Hour', 'Apr 30, 2025', 'April 30, 2025', false),
    new EpisodeItem('Yesterday: Economy', 'The Daily', 'Apr 29, 2025', 'April 29, 2025', false),
    new EpisodeItem('GPT-5 Released', 'Tech Weekly', 'Apr 29, 2025', 'April 29, 2025', false)
  ];

  private onSearchClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: open search (no outgoing edge in state_graph)');
  }

  private onFilterClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: open filter dialog (no outgoing edge in state_graph)');
  }

  private onMoreOptionsClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: open overflow menu (no outgoing edge in state_graph)');
  }

  private onMarkAsReadClick(index: number): void {
    hilog.info(0x0000, TAG, `mark as read tapped index=%{public}d`, index);
  }

  private onEpisodeClick(index: number): void {
    hilog.info(0x0000, TAG, `episode tapped index=%{public}d`, index);
  }

  private onBottomNavClick(tab: string): void {
    hilog.warn(0x0000, TAG, `TODO: switch bottom nav tab to %{public}s (no outgoing edge in state_graph)`, tab);
  }

  build() {
    Column() {
      this.TopToolbar()

      List() {
        ForEach(this.episodes, (item: EpisodeItem, index: number) => {
          ListItem() {
            EpisodeRow({
              item: item,
              rowIndex: index,
              onRowTap: (i: number) => this.onEpisodeClick(i),
              onMarkAsReadTap: (i: number) => this.onMarkAsReadClick(i)
            })
          }
        }, (item: EpisodeItem, index: number) => `${index}-${item.episodeTitle}`)
      }
      .id('recyclerView')
      .layoutWeight(1)
      .width('100%')
      .divider({ strokeWidth: 1, color: $r('app.color.outline') })

      this.BottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  TopToolbar() {
    Row() {
      Text('Episodes')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)
        .padding({ left: 16 })

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_search'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
      }
      .id('action_search')
      .accessibilityText('Search')
      .accessibilityDescription('Search')
      .backgroundColor(Color.Transparent)
      .width(48)
      .height(48)
      .onClick(() => this.onSearchClick())

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_filter'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
      }
      .id('filter_items')
      .accessibilityText('Filter')
      .accessibilityDescription('Filter')
      .backgroundColor(Color.Transparent)
      .width(48)
      .height(48)
      .onClick(() => this.onFilterClick())

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        SymbolGlyph($r('sys.symbol.more'))
          .fontSize(24)
          .fontColor([$r('app.color.on_surface')])
      }
      .accessibilityText('More options')
      .accessibilityDescription('More options')
      .backgroundColor(Color.Transparent)
      .width(48)
      .height(48)
      .margin({ right: 8 })
      .onClick(() => this.onMoreOptionsClick())
    }
    .id('toolbar')
    .width('100%')
    .height(56)
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.surface'))
  }

  @Builder
  BottomNavigation() {
    Row() {
      BottomNavTab({
        idShort: 'bottom_navigation_home',
        label: 'Home',
        selected: false,
        onTabTap: () => this.onBottomNavClick('Home')
      })
      BottomNavTab({
        idShort: 'bottom_navigation_queue',
        label: 'Queue',
        selected: false,
        onTabTap: () => this.onBottomNavClick('Queue')
      })
      BottomNavTab({
        idShort: 'bottom_navigation_inbox',
        label: 'Inbox',
        selected: false,
        onTabTap: () => this.onBottomNavClick('Inbox')
      })
      BottomNavTab({
        idShort: 'bottom_navigation_subscriptions',
        label: 'Subscriptions',
        selected: false,
        onTabTap: () => this.onBottomNavClick('Subscriptions')
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: $r('app.color.outline') })
  }
}

@Component
struct EpisodeRow {
  @ObjectLink item: EpisodeItem;
  @Prop rowIndex: number;
  onRowTap: (i: number) => void = () => {};
  onMarkAsReadTap: (i: number) => void = () => {};

  build() {
    Row() {
      Stack() {
        Text(this.item.feedTitle)
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding(4)
          .textAlign(TextAlign.Center)
      }
      .width(72)
      .height(72)
      .margin({ left: 16, right: 16 })
      .backgroundColor($r('app.color.non_square_icon_background'))

      Column({ space: 4 }) {
        Row({ space: 6 }) {
          if (this.item.inQueue) {
            Image($r('app.media.ic_playlist_play'))
              .width(14)
              .height(14)
              .fillColor($r('app.color.outline'))
              .accessibilityText('In the queue')
              .accessibilityDescription('In the queue')
          }
          Text(this.item.dateShort)
            .fontSize(12)
            .fontColor($r('app.color.outline'))
        }

        Text(this.item.episodeTitle)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ right: 12 })

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_check'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
      }
      .id('secondaryActionButton')
      .accessibilityText('Mark as read')
      .accessibilityDescription('Mark as read')
      .backgroundColor(Color.Transparent)
      .width(48)
      .height(48)
      .margin({ right: 12 })
      .onClick(() => this.onMarkAsReadTap(this.rowIndex))
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => this.onRowTap(this.rowIndex))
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
        .fontColor(this.selected ? $r('app.color.primary') : $r('app.color.on_surface'))
        .fontWeight(this.selected ? FontWeight.Medium : FontWeight.Regular)
    }
    .id(this.idShort)
    .accessibilityText(this.label)
    .accessibilityDescription(this.label)
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onTabTap())
  }
}
