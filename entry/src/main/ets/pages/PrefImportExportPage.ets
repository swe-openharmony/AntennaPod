import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'PrefImportExportPage';

@Entry
@Component
struct PrefImportExportPage {
  @State private automaticDatabaseExport: boolean = false;

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onBackClick(): void {
    router.back();
  }

  private onDatabaseExportClick(): void {
    hilog.info(0x0000, TAG, 'database export clicked');
  }

  private onAutomaticDatabaseExportClick(): void {
    this.automaticDatabaseExport = !this.automaticDatabaseExport;
    hilog.info(0x0000, TAG, `automatic database export: ${this.automaticDatabaseExport}`);
  }

  private onDatabaseImportClick(): void {
    hilog.info(0x0000, TAG, 'database import clicked');
  }

  private onOpmlExportClick(): void {
    hilog.info(0x0000, TAG, 'opml export clicked');
  }

  private onOpmlImportClick(): void {
    hilog.info(0x0000, TAG, 'opml import clicked');
  }

  private onHtmlExportClick(): void {
    hilog.info(0x0000, TAG, 'html export clicked');
  }

  private onFavoritesExportClick(): void {
    hilog.info(0x0000, TAG, 'favorites export clicked');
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
  private PrefRow(title: string, summary: string, onTap: () => void) {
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

        Text('Backup & restore')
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
          // Section: Database
          this.SectionHeader('Database')

          // Database export
          this.PrefRow(
            'Database export',
            'Transfer subscriptions, listened episodes and queue to AntennaPod on another device',
            () => this.onDatabaseExportClick()
          )

          // Automatic database export (with switch)
          Row() {
            Column() {
              Text('Automatic database export')
                .fontSize(16)
                .fontColor($r('app.color.on_surface'))
                .width('100%')
              Text('Create a backup of the AntennaPod database every 3 days. Only keep the 5 most recent backups.')
                .fontSize(14)
                .fontColor($r('app.color.on_background'))
                .opacity(0.7)
                .width('100%')
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Toggle({ type: ToggleType.Switch, isOn: this.automaticDatabaseExport })
              .id('switchWidget')
              .accessibilityText('Automatic database export')
              .accessibilityDescription('Automatic database export')
              .onChange((on: boolean) => {
                this.automaticDatabaseExport = on;
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .accessibilityText('Automatic database export')
          .accessibilityDescription('Automatic database export')
          .onClick(() => this.onAutomaticDatabaseExportClick())

          // Database import
          this.PrefRow(
            'Database import',
            'Import AntennaPod database from another device',
            () => this.onDatabaseImportClick()
          )

          // Section: OPML
          this.SectionHeader('OPML')

          // OPML export
          this.PrefRow(
            'OPML export',
            'Transfer your subscriptions to another podcast app',
            () => this.onOpmlExportClick()
          )

          // OPML import
          this.PrefRow(
            'OPML import',
            'Import your subscriptions from another podcast app',
            () => this.onOpmlImportClick()
          )

          // Section: HTML
          this.SectionHeader('HTML')

          // HTML export
          this.PrefRow(
            'HTML export',
            'Show your subscriptions to a friend',
            () => this.onHtmlExportClick()
          )

          // Favorites export
          this.PrefRow(
            'Favorites export',
            'Export saved favorites to file',
            () => this.onFavoritesExportClick()
          )
        }
        .width('100%')
        .id('recycler_view')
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
