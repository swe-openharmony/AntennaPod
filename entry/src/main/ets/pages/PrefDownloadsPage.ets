import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'PrefDownloadsPage';

interface SettingRow {
  id: string;
  title: string;
  summary: string;
  icon?: Resource;
}

@Entry
@Component
struct PrefDownloadsPage {
  @State private deleteRemovesFromQueue: boolean = true;
  private dataFolderPath: string = '/storage/emulated/0/Android/data/de.danoeh.antennapod.debug/files';

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onBackClick(): void {
    router.back();
  }

  private onChooseDataFolderClick(): void {
    hilog.info(0x0000, TAG, 'choose data folder clicked');
  }

  private onRefreshPodcastsClick(): void {
    hilog.info(0x0000, TAG, 'refresh podcasts clicked');
  }

  private onNewEpisodesActionClick(): void {
    hilog.info(0x0000, TAG, 'new episodes action clicked');
  }

  private onAutomaticDownloadClick(): void {
    hilog.info(0x0000, TAG, 'automatic download clicked');
  }

  private onAutomaticDeletionClick(): void {
    router.pushUrl({ url: 'pages/PrefAutoDeletionPage' })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, `nav to PrefAutoDeletionPage failed: ${err.message}`);
      });
  }

  private onDeleteRemovesQueueClick(): void {
    this.deleteRemovesFromQueue = !this.deleteRemovesFromQueue;
    hilog.info(0x0000, TAG, `delete removes from queue: ${this.deleteRemovesFromQueue}`);
  }

  private onMobileUpdatesClick(): void {
    hilog.info(0x0000, TAG, 'mobile updates clicked');
  }

  private onProxyClick(): void {
    hilog.info(0x0000, TAG, 'proxy clicked');
  }

  @Builder
  private SectionHeader(title: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.primary'))
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 8 })
  }

  @Builder
  private PrefRow(id: string, title: string, summary: string, onTap: () => void) {
    Row() {
      Column() {
        Text(title)
          .fontSize(16)
          .fontColor($r('app.color.on_surface'))
          .width('100%')
        Text(summary)
          .fontSize(14)
          .fontColor($r('app.color.on_background'))
          .opacity(0.7)
          .width('100%')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .id(id)
    .accessibilityText(title)
    .accessibilityDescription(title)
    .onClick(onTap)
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
        .accessibilityText('Navigate up')
        .accessibilityDescription('Navigate up')
        .onClick(() => this.onBackClick())

        Text('Downloads')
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

      Scroll() {
        Column() {
          // Choose data folder
          Row() {
            Image($r('app.media.ic_folder'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 })
            Column() {
              Text('Choose data folder')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text(this.dataFolderPath)
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .id('recycler_view')
          .accessibilityText('Choose data folder')
          .accessibilityDescription('Choose data folder')
          .onClick(() => this.onChooseDataFolderClick())

          // Section: Automation
          this.SectionHeader('Automation')

          // Refresh podcasts
          Row() {
            Image($r('app.media.ic_refresh'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 })
            Column() {
              Text('Refresh podcasts')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text('Specify an interval at which AntennaPod looks for new episodes automatically')
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .accessibilityText('Refresh podcasts')
          .accessibilityDescription('Refresh podcasts')
          .onClick(() => this.onRefreshPodcastsClick())

          // New episodes action
          this.PrefRow(
            'pref_new_episodes_action',
            'New episodes action',
            'Action to take for new episodes',
            () => this.onNewEpisodesActionClick()
          )

          // Automatic download
          Row() {
            Image($r('app.media.ic_download'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 })
            Column() {
              Text('Automatic download')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text('Configure the automatic download of episodes')
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .accessibilityText('Automatic download')
          .accessibilityDescription('Automatic download')
          .onClick(() => this.onAutomaticDownloadClick())

          // Automatic deletion -> navigates to PrefAutoDeletionPage
          Row() {
            Image($r('app.media.ic_delete_auto'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 })
            Column() {
              Text('Automatic deletion')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text('Delete episodes after playing or when automatic download needs space')
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .accessibilityText('Automatic deletion')
          .accessibilityDescription('Automatic deletion')
          .onClick(() => this.onAutomaticDeletionClick())

          // Delete removes from queue (with switch)
          Row() {
            Column() {
              Text('Delete removes from queue')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text('Automatically remove an episode from the queue when it is deleted')
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.deleteRemovesFromQueue })
              .id('switchWidget')
              .accessibilityText('Delete removes from queue')
              .accessibilityDescription('Delete removes from queue')
              .onChange((on: boolean) => {
                this.deleteRemovesFromQueue = on;
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .accessibilityText('Delete removes from queue')
          .accessibilityDescription('Delete removes from queue')
          .onClick(() => this.onDeleteRemovesQueueClick())

          // Section: Details
          this.SectionHeader('Details')

          // Mobile updates
          this.PrefRow(
            'pref_mobile_updates',
            'Mobile updates',
            'Select what should be allowed over the mobile data connection',
            () => this.onMobileUpdatesClick()
          )

          // Proxy
          this.PrefRow(
            'pref_proxy',
            'Proxy',
            'Set a network proxy',
            () => this.onProxyClick()
          )
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
