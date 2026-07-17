import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

interface ThemeOption {
  id: string;
  label: string;
}

@Entry
@Component
struct PrefUserInterfacePage {
  @State private selectedTheme: string = 'themeSystemCard';
  @State private fullBlack: boolean = false;
  @State private dynamicColors: boolean = false;
  @State private useEpisodeCover: boolean = true;
  @State private showRemainingTime: boolean = false;
  @State private adjustMediaInfo: boolean = false;

  private themeOptions: ThemeOption[] = [
    { id: 'themeSystemCard', label: 'Automatic' },
    { id: 'themeLightCard', label: 'Light' },
    { id: 'themeDarkCard', label: 'Dark' }
  ];

  build() {
    Column() {
      // Top bar with Navigate up
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_right_white'))
            .width(24)
            .height(24)
            .rotate({ angle: 180 })
            .fillColor(Color.White)
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .accessibilityText('Navigate up')
        .accessibilityDescription('Navigate up')
        .onClick(() => {
          router.back();
        })

        Text('User interface')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .margin({ left: 16 })

        Blank()
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .backgroundColor('#1F8DBA')

      // Scrollable content
      Scroll() {
        Column() {
          // Theming section
          this.SectionHeader('Theming')

          // Theme cards row
          Row({ space: 12 }) {
            this.ThemeCard({ id: 'themeSystemCard', label: 'Automatic' })
            this.ThemeCard({ id: 'themeLightCard', label: 'Light' })
            this.ThemeCard({ id: 'themeDarkCard', label: 'Dark' })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .justifyContent(FlexAlign.SpaceBetween)

          // Full black switch row
          Row() {
            Column() {
              Text('Full black')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
              Text('Use full black for the dark theme')
                .fontSize(13)
                .fontColor(Color.Gray)
                .margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.fullBlack })
              .id('switchWidget')
              .accessibilityText('Full black')
              .accessibilityDescription('Full black')
              .onChange((isOn: boolean) => {
                this.fullBlack = isOn;
              })
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Full black')
          .accessibilityDescription('Full black')
          .onClick(() => {
            this.fullBlack = !this.fullBlack;
          })

          // Dynamic colors switch row
          Row() {
            Column() {
              Text('Dynamic colors')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
              Text('Adapt app colors based on the wallpaper')
                .fontSize(13)
                .fontColor(Color.Gray)
                .margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.dynamicColors })
              .id('switchWidget')
              .accessibilityText('Dynamic colors')
              .accessibilityDescription('Dynamic colors')
              .onChange((isOn: boolean) => {
                this.dynamicColors = isOn;
              })
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Dynamic colors')
          .accessibilityDescription('Dynamic colors')
          .onClick(() => {
            this.dynamicColors = !this.dynamicColors;
          })

          Divider().color('#E0E0E0').margin({ top: 4, bottom: 4 })

          // Episode information section
          this.SectionHeader('Episode information')

          // Use episode cover
          Row() {
            Column() {
              Text('Use episode cover')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
              Text('Use the episode specific cover in lists whenever available. If unchecked, the app will always use the podcast cover image.')
                .fontSize(13)
                .fontColor(Color.Gray)
                .margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.useEpisodeCover })
              .id('switchWidget')
              .accessibilityText('Use episode cover')
              .accessibilityDescription('Use episode cover')
              .onChange((isOn: boolean) => {
                this.useEpisodeCover = isOn;
              })
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Use episode cover')
          .accessibilityDescription('Use episode cover')
          .onClick(() => {
            this.useEpisodeCover = !this.useEpisodeCover;
          })

          // Show remaining time
          Row() {
            Column() {
              Text('Show remaining time')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
              Text('Display remaining time of episodes when checked. If unchecked, display total duration of episodes.')
                .fontSize(13)
                .fontColor(Color.Gray)
                .margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.showRemainingTime })
              .id('switchWidget')
              .accessibilityText('Show remaining time')
              .accessibilityDescription('Show remaining time')
              .onChange((isOn: boolean) => {
                this.showRemainingTime = isOn;
              })
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Show remaining time')
          .accessibilityDescription('Show remaining time')
          .onClick(() => {
            this.showRemainingTime = !this.showRemainingTime;
          })

          // Adjust media info to playback speed
          Row() {
            Column() {
              Text('Adjust media info to playback speed')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
              Text('Displayed position and duration are adapted to playback speed')
                .fontSize(13)
                .fontColor(Color.Gray)
                .margin({ top: 4 })
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.adjustMediaInfo })
              .id('switchWidget')
              .accessibilityText('Adjust media info to playback speed')
              .accessibilityDescription('Adjust media info to playback speed')
              .onChange((isOn: boolean) => {
                this.adjustMediaInfo = isOn;
              })
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Adjust media info to playback speed')
          .accessibilityDescription('Adjust media info to playback speed')
          .onClick(() => {
            this.adjustMediaInfo = !this.adjustMediaInfo;
          })

          Divider().color('#E0E0E0').margin({ top: 4, bottom: 4 })

          // Swipe actions navigation row (from state_graph edge)
          Row() {
            Column() {
              Text('Swipe actions')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .alignSelf(ItemAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(16)
          .accessibilityText('Swipe actions')
          .accessibilityDescription('Swipe actions')
          .onClick(() => {
            router.pushUrl({ url: 'pages/PrefSwipePage' })
              .catch((err: BusinessError) => {
                hilog.error(0x0000, 'PrefUserInterfacePage', `nav failed: ${err.message}`);
              });
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .align(Alignment.TopStart)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  @Builder
  SectionHeader(title: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1F8DBA')
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })
  }

  @Builder
  ThemeCard(option: ThemeOption) {
    Column() {
      Stack() {
        Column()
          .width(72)
          .height(96)
          .borderRadius(8)
          .backgroundColor(this.themeCardBg(option.id))
          .border({
            width: this.selectedTheme === option.id ? 3 : 1,
            color: this.selectedTheme === option.id ? '#1F8DBA' : '#CCCCCC'
          })
      }

      Text(option.label)
        .fontSize(14)
        .fontColor($r('app.color.on_surface'))
        .margin({ top: 8 })
    }
    .id(option.id)
    .accessibilityText(option.label)
    .accessibilityDescription(option.label)
    .padding(4)
    .onClick(() => {
      this.selectedTheme = option.id;
    })
  }

  private themeCardBg(id: string): string {
    if (id === 'themeLightCard') {
      return '#FFFFFF';
    } else if (id === 'themeDarkCard') {
      return '#222222';
    }
    return '#888888';
  }
}
