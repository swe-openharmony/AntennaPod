import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainStatisticsPage';

@Observed
class PodcastStatItem {
  title: string = '';
  hours: string = '';

  constructor(title: string, hours: string) {
    this.title = title;
    this.hours = hours;
  }
}

@Entry
@Component
struct MainStatisticsPage {
  @State private selectedTab: number = 0;
  @State private podcastStats: PodcastStatItem[] = [
    new PodcastStatItem('The Daily', '0.0 hours'),
    new PodcastStatItem('Tech Weekly', '0.0 hours'),
    new PodcastStatItem('Science Hour', '0.0 hours')
  ];

  private onFilterClick(): void {
    hilog.info(0x0000, TAG, 'filter tapped');
  }

  private onMoreOptionsClick(): void {
    hilog.info(0x0000, TAG, 'more options tapped');
  }

  private onYearsTabClick(): void {
    this.selectedTab = 0;
    hilog.info(0x0000, TAG, 'years tab tapped');
  }

  private onDownloadsTabClick(): void {
    this.selectedTab = 1;
    hilog.info(0x0000, TAG, 'downloads tab tapped');
  }

  private onPodcastRowClick(title: string): void {
    hilog.info(0x0000, TAG, 'podcast row tapped: %{public}s', title);
  }

  private onBottomNavHomeClick(): void {
    router.pushUrl({ url: 'pages/MainHomePage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav home failed: ${err.message}`));
  }

  private onBottomNavQueueClick(): void {
    router.pushUrl({ url: 'pages/MainQueuePage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav queue failed: ${err.message}`));
  }

  private onBottomNavInboxClick(): void {
    router.pushUrl({ url: 'pages/MainInboxPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav inbox failed: ${err.message}`));
  }

  private onBottomNavSubscriptionsClick(): void {
    hilog.info(0x0000, TAG, 'subscriptions tab tapped (no edge in graph)');
  }

  private onBottomNavMoreClick(): void {
    hilog.info(0x0000, TAG, 'more tab tapped (no outgoing edge in graph from main_statistics)');
  }

  @Builder
  TopBar() {
    Row() {
      Text($r('app.string.statistics_label'))
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)
        .padding({ left: 16 })

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_filter'))
          .width(22)
          .height(22)
          .fillColor($r('app.color.on_surface'))
      }
      .id('statistics_filter')
      .accessibilityText('Filter')
      .accessibilityDescription('Filter')
      .backgroundColor(Color.Transparent)
      .width(44)
      .height(44)
      .onClick(() => this.onFilterClick())

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_arrow_down'))
          .width(20)
          .height(20)
          .fillColor($r('app.color.on_surface'))
      }
      .accessibilityText('More options')
      .accessibilityDescription('More options')
      .backgroundColor(Color.Transparent)
      .width(44)
      .height(44)
      .margin({ right: 8 })
      .onClick(() => this.onMoreOptionsClick())
    }
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.surface'))
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  TabStrip() {
    Row() {
      Column() {
        Text('Years')
          .fontSize(14)
          .fontWeight(this.selectedTab === 0 ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.selectedTab === 0 ? $r('app.color.primary') : $r('app.color.on_surface'))
        Divider()
          .strokeWidth(this.selectedTab === 0 ? 3 : 1)
          .color(this.selectedTab === 0 ? $r('app.color.primary') : $r('app.color.outline'))
          .margin({ top: 12 })
          .width('100%')
      }
      .accessibilityText('Years')
      .accessibilityDescription('Years')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onYearsTabClick())

      Column() {
        Text('Downloads')
          .fontSize(14)
          .fontWeight(this.selectedTab === 1 ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.selectedTab === 1 ? $r('app.color.primary') : $r('app.color.on_surface'))
        Divider()
          .strokeWidth(this.selectedTab === 1 ? 3 : 1)
          .color(this.selectedTab === 1 ? $r('app.color.primary') : $r('app.color.outline'))
          .margin({ top: 12 })
          .width('100%')
      }
      .accessibilityText('Downloads')
      .accessibilityDescription('Downloads')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onDownloadsTabClick())
    }
    .width('100%')
    .height(48)
    .backgroundColor($r('app.color.surface'))
  }

  @Builder
  TotalCard() {
    Column() {
      Text('0.0 hours')
        .fontSize(40)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))

      Text('Played between May 2026 and May 2026')
        .fontSize(13)
        .fontColor($r('app.color.outline'))
        .margin({ top: 6 })
        .textAlign(TextAlign.Center)
    }
    .id('viewpager')
    .width('100%')
    .padding({ top: 24, bottom: 24, left: 16, right: 16 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  PodcastRow(item: PodcastStatItem) {
    Row() {
      Image($r('app.media.app_icon'))
        .width(40)
        .height(40)
        .borderRadius(4)
        .objectFit(ImageFit.Cover)

      Column() {
        Text(item.title)
          .fontSize(15)
          .fontColor($r('app.color.on_surface'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.hours)
          .fontSize(12)
          .fontColor($r('app.color.outline'))
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
    }
    .accessibilityText(item.title)
    .accessibilityDescription(item.title)
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .onClick(() => this.onPodcastRowClick(item.title))
  }

  @Builder
  BottomNavigation() {
    Row() {
      Column() {
        Image($r('app.media.ic_feed'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
        Text('Home')
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .margin({ top: 2 })
      }
      .id('bottom_navigation_home')
      .accessibilityText('Home')
      .accessibilityDescription('Home')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onBottomNavHomeClick())

      Column() {
        Image($r('app.media.ic_playlist_play'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
        Text('Queue')
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .margin({ top: 2 })
      }
      .id('bottom_navigation_queue')
      .accessibilityText('Queue')
      .accessibilityDescription('Queue')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onBottomNavQueueClick())

      Column() {
        Image($r('app.media.ic_inbox'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
        Text('Inbox')
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .margin({ top: 2 })
      }
      .id('bottom_navigation_inbox')
      .accessibilityText('Inbox')
      .accessibilityDescription('Inbox')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onBottomNavInboxClick())

      Column() {
        Image($r('app.media.ic_subscriptions_black'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
        Text('Subscriptions')
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .margin({ top: 2 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .id('bottom_navigation_subscriptions')
      .accessibilityText('Subscriptions')
      .accessibilityDescription('Subscriptions')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onBottomNavSubscriptionsClick())

      Column() {
        Image($r('app.media.ic_arrow_down'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
        Text('More')
          .fontSize(11)
          .fontColor($r('app.color.on_surface'))
          .margin({ top: 2 })
      }
      .id('bottom_navigation_more')
      .accessibilityText('More')
      .accessibilityDescription('More')
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onBottomNavMoreClick())
    }
    .width('100%')
    .height(64)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: $r('app.color.outline') })
  }

  build() {
    Column() {
      this.TopBar()
      this.TabStrip()

      Scroll() {
        Column() {
          this.TotalCard()

          Divider()
            .color($r('app.color.outline'))
            .strokeWidth(1)

          List({ space: 0 }) {
            ForEach(this.podcastStats, (item: PodcastStatItem, index: number) => {
              ListItem() {
                this.PodcastRow(item)
              }
            }, (item: PodcastStatItem, index: number) => `ps-${index}-${item.title}`)
          }
          .id('statistics_list')
          .listDirection(Axis.Vertical)
          .scrollBar(BarState.Off)
          .width('100%')

          Blank().height(16)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
      .backgroundColor($r('app.color.background'))

      this.BottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
