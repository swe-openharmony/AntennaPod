import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainDownloadsPage';

@Entry
@Component
struct MainDownloadsPage {
  @State private selectedTab: string = 'more';

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onSearchClick(): void {
    hilog.info(0x0000, TAG, 'search clicked');
  }

  private onDownloadLogClick(): void {
    hilog.info(0x0000, TAG, 'download log clicked');
  }

  private onMoreOptionsClick(): void {
    hilog.info(0x0000, TAG, 'more options clicked');
  }

  private onBottomNavClick(tabId: string): void {
    this.selectedTab = tabId;
    hilog.info(0x0000, TAG, `bottom nav tab: ${tabId}`);
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Text('Downloads')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .layoutWeight(1)
          .margin({ left: 16 })

        Row({ space: 4 }) {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Image($r('app.media.ic_search'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
          }
          .backgroundColor(Color.Transparent)
          .width(44)
          .height(44)
          .id('action_search')
          .accessibilityText('Search')
          .accessibilityDescription('Search')
          .onClick(() => this.onSearchClick())

          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Image($r('app.media.ic_history'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
          }
          .backgroundColor(Color.Transparent)
          .width(44)
          .height(44)
          .id('action_download_logs')
          .accessibilityText('Download log')
          .accessibilityDescription('Download log')
          .onClick(() => this.onDownloadLogClick())

          Button({ type: ButtonType.Circle, stateEffect: true }) {
            SymbolGlyph($r('sys.symbol.more'))
              .fontSize(22)
              .fontColor([$r('app.color.on_surface')])
          }
          .backgroundColor(Color.Transparent)
          .width(44)
          .height(44)
          .accessibilityText('More options')
          .accessibilityDescription('More options')
          .onClick(() => this.onMoreOptionsClick())
        }
        .margin({ right: 8 })
      }
      .id('toolbar')
      .accessibilityText('Downloads')
      .accessibilityDescription('Downloads')
      .width('100%')
      .height(56)
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.background'))

      // Empty state - "No downloaded episodes"
      Column() {
        Image($r('app.media.ic_download'))
          .width(56)
          .height(56)
          .fillColor($r('app.color.on_surface'))
          .margin({ bottom: 12 })

        Text('No downloaded episodes')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .textAlign(TextAlign.Center)
          .margin({ bottom: 8 })

        Text('You can download episodes on the podcast details screen.')
          .fontSize(14)
          .fontColor($r('app.color.outline'))
          .textAlign(TextAlign.Center)
          .padding({ left: 32, right: 32 })
      }
      .layoutWeight(1)
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // Bottom navigation
      Row() {
        BottomNavItem({
          label: 'Home',
          icon: $r('app.media.ic_feed'),
          tabId: 'home',
          selected: this.selectedTab === 'home',
          onTap: (id: string) => this.onBottomNavClick(id)
        })
          .id('bottom_navigation_home')

        BottomNavItem({
          label: 'Queue',
          icon: $r('app.media.ic_playlist_play'),
          tabId: 'queue',
          selected: this.selectedTab === 'queue',
          onTap: (id: string) => this.onBottomNavClick(id)
        })
          .id('bottom_navigation_queue')

        BottomNavItem({
          label: 'Inbox',
          icon: $r('app.media.ic_inbox'),
          tabId: 'inbox',
          selected: this.selectedTab === 'inbox',
          onTap: (id: string) => this.onBottomNavClick(id)
        })
          .id('bottom_navigation_inbox')

        BottomNavItem({
          label: 'Subscriptions',
          icon: $r('app.media.ic_subscriptions_black'),
          tabId: 'subscriptions',
          selected: this.selectedTab === 'subscriptions',
          onTap: (id: string) => this.onBottomNavClick(id)
        })
          .id('bottom_navigation_subscriptions')

        BottomNavItem({
          label: 'More',
          icon: $r('app.media.ic_settings'),
          tabId: 'more',
          selected: this.selectedTab === 'more',
          onTap: (id: string) => this.onBottomNavClick(id)
        })
          .id('bottom_navigation_more')
      }
      .width('100%')
      .height(72)
      .backgroundColor($r('app.color.surface'))
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}

@Component
struct BottomNavItem {
  @Prop label: string;
  @Prop icon: Resource;
  @Prop tabId: string;
  @Prop selected: boolean;
  onTap: (tabId: string) => void = () => {};

  build() {
    Column() {
      Stack() {
        if (this.selected) {
          Column()
            .width(56)
            .height(32)
            .borderRadius(16)
            .backgroundColor($r('app.color.light_gray'))
        }
        Image(this.icon)
          .width(24)
          .height(24)
          .fillColor($r('app.color.on_surface'))
      }
      .height(36)

      Text(this.label)
        .fontSize(12)
        .fontColor($r('app.color.on_surface'))
        .fontWeight(this.selected ? FontWeight.Medium : FontWeight.Regular)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .accessibilityText(this.label)
    .accessibilityDescription(this.label)
    .onClick(() => this.onTap(this.tabId))
  }
}
