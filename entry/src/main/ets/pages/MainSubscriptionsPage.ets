import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { FeedData, readLifecycleState } from '../common/EpisodeLifecycleStore';

const TAG = 'MainSubscriptionsPage';

@Entry
@Component
struct MainSubscriptionsPage {
  @State private loading: boolean = true;
  @State private subscribedFeed: FeedData | null = null;

  aboutToAppear(): void {
    this.restoreSubscription();
  }

  private context(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private async restoreSubscription(): Promise<void> {
    this.loading = true;
    try {
      const state = await readLifecycleState(this.context());
      this.subscribedFeed = state.subscribed ? state.feed : null;
    } catch (error) {
      hilog.error(0x0000, TAG, 'subscription restore failed: %{public}s', String(error));
      this.subscribedFeed = null;
    }
    this.loading = false;
  }

  private openSubscribedFeed(): void {
    if (!this.subscribedFeed) {
      return;
    }
    router.pushUrl({
      url: 'pages/OnlineFeedViewPage',
      params: { feedUrl: this.subscribedFeed.url }
    }).catch((err: BusinessError) => {
      hilog.error(0x0000, TAG, 'nav OnlineFeedViewPage failed: %{public}s', err.message);
    });
  }

  private onAddPodcastClick(): void {
    router.pushUrl({ url: 'pages/MainAddPodcastPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, 'nav MainAddPodcastPage failed: %{public}s', err.message);
      });
  }

  @Builder
  private TopAppBar() {
    Row() {
      Text('Subscriptions')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)
        .padding({ left: 16 });
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_search'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'));
      }
      .accessibilityText('Search')
      .accessibilityDescription('Search')
      .backgroundColor(Color.Transparent)
      .width(44)
      .height(44);
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_arrow_down'))
          .width(20)
          .height(20)
          .fillColor($r('app.color.on_surface'));
      }
      .accessibilityText('More options')
      .accessibilityDescription('More options')
      .backgroundColor(Color.Transparent)
      .width(44)
      .height(44)
      .margin({ right: 8 });
    }
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.surface'))
    .alignItems(VerticalAlign.Center);
  }

  @Builder
  private SubscriptionContent() {
    if (this.loading) {
      Column() {
        Text('Loading subscriptions')
          .fontSize(16)
          .fontColor($r('app.color.on_surface'));
      }
      .layoutWeight(1)
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center);
    } else if (this.subscribedFeed) {
      Column() {
        Column({ space: 8 }) {
          Image($r('app.media.app_icon'))
            .width(112)
            .height(112)
            .borderRadius(8);
          Text(this.subscribedFeed.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .maxLines(2)
            .textAlign(TextAlign.Center);
        }
        .accessibilityText(this.subscribedFeed.title)
        .accessibilityDescription(this.subscribedFeed.title)
        .width(160)
        .padding(12)
        .onClick(() => this.openSubscribedFeed());
      }
      .layoutWeight(1)
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 8, top: 8 });
    } else {
      Column({ space: 12 }) {
        Image($r('app.media.ic_subscriptions_black'))
          .width(56)
          .height(56)
          .fillColor($r('app.color.outline'));
        Text('No subscriptions')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'));
      }
      .layoutWeight(1)
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center);
    }
  }

  @Builder
  private BottomNavigation() {
    Row() {
      this.BottomTab('Home', $r('app.media.ic_feed'), false);
      this.BottomTab('Queue', $r('app.media.ic_playlist_play'), false);
      this.BottomTab('Inbox', $r('app.media.ic_inbox'), false);
      this.BottomTab('Subscriptions', $r('app.media.ic_subscriptions_black'), true);
      this.BottomTab('More', $r('app.media.ic_arrow_down'), false);
    }
    .width('100%')
    .height(64)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: $r('app.color.outline') });
  }

  @Builder
  private BottomTab(label: string, icon: Resource, selected: boolean) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor(selected ? $r('app.color.primary') : $r('app.color.on_surface'));
      Text(label)
        .fontSize(11)
        .fontColor(selected ? $r('app.color.primary') : $r('app.color.on_surface'))
        .margin({ top: 2 });
    }
    .accessibilityText(label)
    .accessibilityDescription(label)
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        this.TopAppBar();
        this.SubscriptionContent();
        this.BottomNavigation();
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'));

      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_add'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_primary'));
      }
      .accessibilityText('Add podcast')
      .accessibilityDescription('Add podcast')
      .backgroundColor($r('app.color.primary'))
      .width(56)
      .height(56)
      .margin({ right: 16, bottom: 80 })
      .onClick(() => this.onAddPodcastClick());
    }
    .width('100%')
    .height('100%');
  }
}
