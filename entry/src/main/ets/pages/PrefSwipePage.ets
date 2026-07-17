import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'PrefSwipePage';

interface SwipeCategory {
  id: string;
  title: string;
}

@Entry
@Component
struct PrefSwipePage {
  @State private categories: SwipeCategory[] = [
    { id: 'row_queue', title: 'Queue' },
    { id: 'row_inbox', title: 'Inbox' },
    { id: 'row_episodes', title: 'Episodes' },
    { id: 'row_downloads', title: 'Downloads' },
    { id: 'row_playback_history', title: 'Playback history' },
    { id: 'row_favorites', title: 'Favorites' },
    { id: 'row_individual_subscription', title: 'Individual subscription' }
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onBackClick(): void {
    router.back();
  }

  private onCategoryClick(category: SwipeCategory): void {
    hilog.info(0x0000, TAG, `category tapped: ${category.title}`);
  }

  @Builder
  private CategoryRow(category: SwipeCategory) {
    Row() {
      Text(category.title)
        .fontSize(16)
        .fontColor($r('app.color.on_surface'))
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 42, right: 42, top: 28, bottom: 28 })
    .id(category.id)
    .accessibilityText(category.title)
    .accessibilityDescription(category.title)
    .onClick(() => this.onCategoryClick(category))
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_right_white'))
            .width(24)
            .height(24)
            .rotate({ angle: 180 })
            .fillColor($r('app.color.on_surface'))
        }
        .backgroundColor(Color.Transparent)
        .width(44)
        .height(44)
        .margin({ left: 4 })
        .id('navigate_up')
        .accessibilityText('Navigate up')
        .accessibilityDescription('Navigate up')
        .onClick(() => this.onBackClick())

        Text('Swipe actions')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .layoutWeight(1)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .backgroundColor($r('app.color.surface'))
      .alignItems(VerticalAlign.Center)

      // Scrollable list of swipe categories
      List() {
        ForEach(this.categories, (item: SwipeCategory) => {
          ListItem() {
            this.CategoryRow(item)
          }
        }, (item: SwipeCategory) => item.id)
      }
      .id('recycler_view')
      .layoutWeight(1)
      .width('100%')
      .divider({
        strokeWidth: 1,
        color: $r('app.color.on_background'),
        startMargin: 42,
        endMargin: 42
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
