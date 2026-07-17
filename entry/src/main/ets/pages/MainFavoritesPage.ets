import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainFavoritesPage';

@Entry
@Component
struct MainFavoritesPage {
  @State private selectedTab: string = 'more';

  private onSearchClick(): void {
    hilog.info(0x0000, TAG, 'search tapped — no outgoing edge in spec');
  }

  private onMoreOptionsClick(): void {
    hilog.info(0x0000, TAG, 'more options tapped — no outgoing edge in spec');
  }

  private navigateToTab(target: string): void {
    let url: string = '';
    switch (target) {
      case 'home':
        url = 'pages/HomeDefaultPage';
        break;
      case 'queue':
        url = 'pages/QueueDefaultPage';
        break;
      case 'inbox':
        url = 'pages/InboxDefaultPage';
        break;
      case 'subscriptions':
        url = 'pages/SubscriptionsDefaultPage';
        break;
      default:
        return;
    }
    router.pushUrl({ url: url })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to ${url} failed: ${err.message}`);
      });
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Text('Favorites')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .layoutWeight(1)
          .margin({ left: 16 })

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_search'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.on_surface'))
        }
        .backgroundColor(Color.Transparent)
        .width(48)
        .height(48)
        .id('action_search')
        .accessibilityText('Search')
        .accessibilityDescription('Search')
        .onClick(() => this.onSearchClick())

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Text('⋮')
            .fontSize(24)
            .fontColor($r('app.color.on_surface'))
        }
        .backgroundColor(Color.Transparent)
        .width(48)
        .height(48)
        .accessibilityText('More options')
        .accessibilityDescription('More options')
        .onClick(() => this.onMoreOptionsClick())
      }
      .width('100%')
      .height(56)
      .padding({ right: 8 })
      .backgroundColor($r('app.color.surface'))

      // Empty state body
      Column() {
        Image($r('app.media.ic_star_border'))
          .width(64)
          .height(64)
          .fillColor($r('app.color.outline'))
          .margin({ bottom: 8 })

        Text('No favorites')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .margin({ bottom: 8 })

        Text('Mark episodes as favorites by tapping the star icon.')
          .fontSize(14)
          .fontColor($r('app.color.outline'))
          .textAlign(TextAlign.Center)
          .padding({ left: 32, right: 32 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // Bottom navigation
      Row() {
        this.BottomNavItem('home', 'Home', $r('app.media.ic_feed_black'))
        this.BottomNavItem('queue', 'Queue', $r('app.media.ic_playlist_play_black'))
        this.BottomNavItem('inbox', 'Inbox', $r('app.media.ic_inbox'))
        this.BottomNavItem('subscriptions', 'Subscriptions', $r('app.media.ic_subscriptions_black'))
        this.BottomNavItem('more', 'More', $r('app.media.ic_settings'))
      }
      .width('100%')
      .height(72)
      .backgroundColor($r('app.color.surface'))
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  BottomNavItem(target: string, label: string, icon: Resource) {
    Column() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor(this.selectedTab === target
          ? $r('app.color.primary')
          : $r('app.color.outline'))
        .margin({ bottom: 4 })

      Text(label)
        .fontSize(12)
        .fontColor(this.selectedTab === target
          ? $r('app.color.primary')
          : $r('app.color.outline'))
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .id(`bottom_navigation_${target}`)
    .accessibilityText(label)
    .accessibilityDescription(label)
    .onClick(() => {
      if (target === 'more') {
        // Already on a More sub-page; tapping More is a no-op here
        return;
      }
      this.navigateToTab(target);
    })
  }
}
