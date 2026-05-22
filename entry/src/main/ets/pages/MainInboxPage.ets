import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'MainInboxPage';

@Entry
@Component
struct MainInboxPage {
  private onSearchClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: open search (no outgoing edge in state_graph)');
  }

  private onMoreOptionsClick(): void {
    hilog.warn(0x0000, TAG, 'TODO: open overflow menu (no outgoing edge in state_graph)');
  }

  private onBottomNavClick(tab: string): void {
    hilog.warn(0x0000, TAG, `TODO: switch bottom nav tab to %{public}s (no outgoing edge in state_graph)`, tab);
  }

  build() {
    Column() {
      this.TopToolbar()

      Stack() {
        Column({ space: 12 }) {
          Image($r('app.media.ic_inbox'))
            .width(84)
            .height(84)
            .fillColor($r('app.color.outline'))
            .id('emptyViewIcon')

          Text('No episodes in the inbox')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .id('emptyViewTitle')
            .textAlign(TextAlign.Center)

          Text('When new episodes arrive, they will be shown here. You can then decide if you are interested in them or not.')
            .fontSize(14)
            .fontColor($r('app.color.outline'))
            .id('emptyViewMessage')
            .textAlign(TextAlign.Center)
            .padding({ left: 32, right: 32 })
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .width('100%')
      }
      .id('swipeRefresh')
      .layoutWeight(1)
      .width('100%')

      this.BottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  TopToolbar() {
    Row() {
      Text('Inbox')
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
        idShort: 'bottom_navigation_subscriptions',
        label: 'Subscriptions',
        selected: false,
        onTabTap: () => this.onBottomNavClick('Subscriptions')
      })
      BottomNavTab({
        idShort: 'bottom_navigation_more',
        label: 'More',
        selected: false,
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
