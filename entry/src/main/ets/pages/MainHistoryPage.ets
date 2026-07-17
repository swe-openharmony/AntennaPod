import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'MainHistoryPage';

@Entry
@Component
struct MainHistoryPage {
  private onBottomNavClick(tab: string): void {
    hilog.warn(0x0000, TAG, 'TODO: switch bottom nav tab to %{public}s (no outgoing edge in state_graph)', tab);
  }

  build() {
    Column() {
      this.TopToolbar()

      Stack() {
        Column({ space: 12 }) {
          Image($r('app.media.ic_history'))
            .width(84)
            .height(84)
            .fillColor($r('app.color.outline'))
            .id('emptyViewIcon')

          Text('No history')
            .id('emptyViewTitle')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))

          Text('After you listen to an episode, it will appear here.')
            .id('emptyViewMessage')
            .fontSize(14)
            .fontColor($r('app.color.on_surface'))
            .textAlign(TextAlign.Center)
            .maxLines(3)
            .padding({ left: 32, right: 32 })
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .alignContent(Alignment.Center)

      this.BottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  TopToolbar() {
    Row() {
      Text('Playback history')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)
        .padding({ left: 16 })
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
      BottomNavTab({
        idShort: 'bottom_navigation_more',
        label: 'More',
        selected: true,
        onTabTap: () => this.onBottomNavClick('More')
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor($r('app.color.surface'))
    .border({ width: { top: 1 }, color: $r('app.color.outline') })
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
