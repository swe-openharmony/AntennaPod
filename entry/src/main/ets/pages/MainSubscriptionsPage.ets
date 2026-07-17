import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainSubscriptionsPage';

@Observed
class SubscriptionItem {
  title: string = '';
  cover: Resource;

  constructor(title: string, cover: Resource) {
    this.title = title;
    this.cover = cover;
  }
}

@Entry
@Component
struct MainSubscriptionsPage {
  @State private subscriptions: SubscriptionItem[] = [
    new SubscriptionItem('Science Hour', $r('app.media.app_icon')),
    new SubscriptionItem('Tech Weekly', $r('app.media.app_icon')),
    new SubscriptionItem('The Daily', $r('app.media.app_icon'))
  ];

  private onSearchClick(): void {
    hilog.info(0x0000, TAG, 'search tapped (no outgoing edge in spec)');
  }

  private onMoreOptionsClick(): void {
    hilog.info(0x0000, TAG, 'more options tapped (no outgoing edge in spec)');
  }

  private onSubscriptionItemClick(title: string): void {
    hilog.info(0x0000, TAG, 'subscription tapped: %{public}s', title);
  }

  private onAddPodcastClick(): void {
    hilog.info(0x0000, TAG, 'add podcast tapped (no outgoing edge in spec)');
  }

  private onBottomNavHomeClick(): void {
    hilog.info(0x0000, TAG, 'bottom nav home tapped (no outgoing edge in spec)');
  }

  private onBottomNavQueueClick(): void {
    hilog.info(0x0000, TAG, 'bottom nav queue tapped (no outgoing edge in spec)');
  }

  private onBottomNavInboxClick(): void {
    hilog.info(0x0000, TAG, 'bottom nav inbox tapped (no outgoing edge in spec)');
  }

  private onBottomNavMoreClick(): void {
    hilog.info(0x0000, TAG, 'bottom nav more tapped (no outgoing edge in spec)');
  }

  @Builder
  TopAppBar() {
    Row() {
      Text('Subscriptions')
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
    .id('toolbar')
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.surface'))
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  SubscriptionTile(item: SubscriptionItem) {
    Column() {
      Image(item.cover)
        .width('100%')
        .aspectRatio(1)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      Text(item.title)
        .fontSize(13)
        .fontColor($r('app.color.on_surface'))
        .margin({ top: 6 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Center)
    }
    .accessibilityText(item.title)
    .accessibilityDescription(item.title)
    .padding(8)
    .onClick(() => this.onSubscriptionItemClick(item.title))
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
          .fillColor($r('app.color.primary'))
        Text('Subscriptions')
          .fontSize(11)
          .fontColor($r('app.color.primary'))
          .margin({ top: 2 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .height('100%')
      .justifyContent(FlexAlign.Center)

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
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        this.TopAppBar()

        Grid() {
          ForEach(this.subscriptions, (item: SubscriptionItem, index: number) => {
            GridItem() {
              this.SubscriptionTile(item)
            }
          }, (item: SubscriptionItem, index: number) => `sub-${index}-${item.title}`)
        }
        .id('subscriptions_grid')
        .columnsTemplate('1fr 1fr 1fr')
        .columnsGap(4)
        .rowsGap(4)
        .padding(8)
        .layoutWeight(1)
        .width('100%')
        .backgroundColor($r('app.color.background'))

        this.BottomNavigation()
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'))

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_add'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_primary'))
      }
      .id('subscriptions_add')
      .accessibilityText('Add podcast')
      .accessibilityDescription('Add podcast')
      .backgroundColor($r('app.color.primary'))
      .width(56)
      .height(56)
      .margin({ right: 16, bottom: 80 })
      .onClick(() => this.onAddPodcastClick())
    }
    .width('100%')
    .height('100%')
  }
}
