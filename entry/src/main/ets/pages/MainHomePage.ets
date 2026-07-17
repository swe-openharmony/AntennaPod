import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainHomePage';

@Observed
class ContinueListeningItem {
  title: string = '';
  feed: string = '';
  dateShort: string = '';
  dateLong: string = '';

  constructor(title: string, feed: string, dateShort: string, dateLong: string) {
    this.title = title;
    this.feed = feed;
    this.dateShort = dateShort;
    this.dateLong = dateLong;
  }
}

@Observed
class DiscoveryItem {
  title: string = '';
  cover: Resource;

  constructor(title: string, cover: Resource) {
    this.title = title;
    this.cover = cover;
  }
}

@Entry
@Component
struct MainHomePage {
  @State private continueListening: ContinueListeningItem[] = [
    new ContinueListeningItem('Today: Election Update', 'The Daily', 'Apr 30, 2025', 'April 30, 2025'),
    new ContinueListeningItem('Apple WWDC Recap', 'Tech Weekly', 'Apr 30, 2025', 'April 30, 2025')
  ];

  @State private discovery: DiscoveryItem[] = [
    new DiscoveryItem('The Daily', $r('app.media.app_icon')),
    new DiscoveryItem('Tech Weekly', $r('app.media.app_icon')),
    new DiscoveryItem('Science Hour', $r('app.media.app_icon'))
  ];

  private onSearchClick(): void {
    router.pushUrl({ url: 'pages/HomeSearchPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav search failed: ${err.message}`));
  }

  private onMoreOptionsClick(): void {
    router.pushUrl({ url: 'pages/HomeOverflowMenuPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav overflow failed: ${err.message}`));
  }

  private onQueueMoreClick(): void {
    router.pushUrl({ url: 'pages/MainQueuePage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav queue failed: ${err.message}`));
  }

  private onInboxMoreClick(): void {
    router.pushUrl({ url: 'pages/MainInboxPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav inbox failed: ${err.message}`));
  }

  private onEpisodesMoreClick(): void {
    router.pushUrl({ url: 'pages/MainEpisodesPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav episodes failed: ${err.message}`));
  }

  private onSubscriptionsMoreClick(): void {
    router.pushUrl({ url: 'pages/MainSubscriptionsPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav subscriptions failed: ${err.message}`));
  }

  private onDownloadsMoreClick(): void {
    router.pushUrl({ url: 'pages/MainDownloadsPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav downloads failed: ${err.message}`));
  }

  private onMarkAsReadClick(index: number): void {
    hilog.info(0x0000, TAG, `mark as read tapped index=%{public}d`, index);
  }

  private onEpisodeCardClick(index: number): void {
    hilog.info(0x0000, TAG, `episode card tapped index=%{public}d`, index);
  }

  private onDiscoveryCoverClick(title: string): void {
    hilog.info(0x0000, TAG, `discovery cover tapped: %{public}s`, title);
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
    router.pushUrl({ url: 'pages/MainSubscriptionsPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav subscriptions failed: ${err.message}`));
  }

  private onBottomNavMoreClick(): void {
    router.pushUrl({ url: 'pages/MainMorePopupPage' })
      .catch((err: BusinessError) => hilog.error(0x0000, TAG, `nav more popup failed: ${err.message}`));
  }

  @Builder
  TopToolbar() {
    Row() {
      Text($r('app.string.home_label'))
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
      .width(44)
      .height(44)
      .onClick(() => this.onSearchClick())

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
  SectionHeader(title: string, moreLabel: string, onMoreTap: () => void, moreId?: string) {
    Row() {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)

      Button() {
        Text(moreLabel)
          .fontSize(14)
          .fontColor($r('app.color.primary'))
      }
      .id(moreId ?? 'moreButton')
      .accessibilityText(moreLabel)
      .accessibilityDescription(moreLabel)
      .backgroundColor(Color.Transparent)
      .height(36)
      .onClick(() => onMoreTap())
    }
    .width('100%')
    .padding({ left: 16, right: 8, top: 12, bottom: 8 })
  }

  @Builder
  ContinueListeningCard(item: ContinueListeningItem, index: number) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Column() {
          Image($r('app.media.app_icon'))
            .width('100%')
            .height(120)
            .objectFit(ImageFit.Cover)

          Column() {
            Text(item.title)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.on_surface'))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(item.feed)
              .fontSize(12)
              .fontColor($r('app.color.outline'))
              .margin({ top: 4 })

            Row() {
              Text(item.dateShort)
                .fontSize(12)
                .fontColor($r('app.color.outline'))
              Text(' · ')
                .fontSize(12)
                .fontColor($r('app.color.outline'))
              Text(item.dateLong)
                .fontSize(12)
                .fontColor($r('app.color.outline'))
            }
            .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .padding(12)
          .width('100%')
        }
        .width('100%')

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_check'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.on_primary'))
        }
        .id('secondaryActionIcon')
        .accessibilityText('Mark as read')
        .accessibilityDescription('Mark as read')
        .backgroundColor($r('app.color.primary'))
        .width(36)
        .height(36)
        .margin({ top: 8, right: 8 })
        .onClick(() => this.onMarkAsReadClick(index))
      }
    }
    .id('card')
    .accessibilityText('Mark as read')
    .accessibilityDescription('Mark as read')
    .width(220)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .margin({ left: 16, bottom: 4 })
    .clip(true)
    .onClick(() => this.onEpisodeCardClick(index))
  }

  @Builder
  DiscoveryCover(item: DiscoveryItem) {
    Column() {
      Image(item.cover)
        .id('discovery_cover')
        .accessibilityText(item.title)
        .accessibilityDescription(item.title)
        .width(96)
        .height(96)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .onClick(() => this.onDiscoveryCoverClick(item.title))

      Text(item.title)
        .fontSize(12)
        .fontColor($r('app.color.on_surface'))
        .margin({ top: 6 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(96)
        .textAlign(TextAlign.Center)
    }
    .margin({ left: 16, bottom: 8 })
  }

  @Builder
  EmptyHint(text: string) {
    Text(text)
      .fontSize(13)
      .fontColor($r('app.color.outline'))
      .padding({ left: 16, right: 16, bottom: 12 })
      .width('100%')
  }

  @Builder
  BottomNavigation() {
    Row() {
      Column() {
        Image($r('app.media.ic_feed'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.primary'))
        Text('Home')
          .fontSize(11)
          .fontColor($r('app.color.primary'))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)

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
      this.TopToolbar()

      Scroll() {
        Column() {
          this.SectionHeader('Continue listening', 'Queue »', () => this.onQueueMoreClick(), 'moreButton')

          List({ space: 0 }) {
            ForEach(this.continueListening, (item: ContinueListeningItem, index: number) => {
              ListItem() {
                this.ContinueListeningCard(item, index)
              }
            }, (item: ContinueListeningItem, index: number) => `cl-${index}-${item.title}`)
          }
          .id('recyclerView')
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(220)

          this.SectionHeader('See what’s new', 'Inbox »', () => this.onInboxMoreClick(), 'moreButton')
          this.EmptyHint('New episodes will show up here. You can then decide whether you are interested in them.')

          this.SectionHeader('Get surprised', 'Episodes »', () => this.onEpisodesMoreClick(), 'moreButton')
          this.EmptyHint('You already played all recent episodes. Nothing to be surprised here ;)')

          this.SectionHeader('Check your classics', 'Subscriptions »', () => this.onSubscriptionsMoreClick(), 'moreButton')

          List({ space: 0 }) {
            ForEach(this.discovery, (item: DiscoveryItem, index: number) => {
              ListItem() {
                this.DiscoveryCover(item)
              }
            }, (item: DiscoveryItem, index: number) => `dc-${index}-${item.title}`)
          }
          .id('recyclerView')
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(140)

          this.SectionHeader('Manage downloads', 'Downloads »', () => this.onDownloadsMoreClick(), 'moreButton')
          this.EmptyHint('You can download any episode to listen to it offline.')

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
