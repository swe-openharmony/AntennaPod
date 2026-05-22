import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'PrefAutoDeletionPage';

interface DeletionPref {
  id: string;
  title: string;
  summary: string;
}

@Entry
@Component
struct PrefAutoDeletionPage {
  @State private deleteAfterPlaying: boolean = false;
  @State private autoDeleteLocal: boolean = false;
  @State private keepFavorites: boolean = true;
  @State private deleteBeforeAutoDownload: boolean = false;

  private prefs: DeletionPref[] = [
    {
      id: 'delete_after_playing',
      title: 'Delete after playing',
      summary: 'Delete episode when playback completes'
    },
    {
      id: 'auto_delete_local',
      title: 'Auto delete from local folders',
      summary: 'Include local folders in Auto delete functionality'
    },
    {
      id: 'keep_favorites',
      title: 'Keep favorite episodes',
      summary: 'Keep episodes when they are marked favorite'
    },
    {
      id: 'delete_before_auto_download',
      title: 'Delete before auto download',
      summary: 'Episodes that should be eligible for removal if Auto Download needs space for new episodes'
    }
  ];

  private getToggleValue(id: string): boolean {
    if (id === 'delete_after_playing') {
      return this.deleteAfterPlaying;
    } else if (id === 'auto_delete_local') {
      return this.autoDeleteLocal;
    } else if (id === 'keep_favorites') {
      return this.keepFavorites;
    } else {
      return this.deleteBeforeAutoDownload;
    }
  }

  private setToggleValue(id: string, value: boolean): void {
    if (id === 'delete_after_playing') {
      this.deleteAfterPlaying = value;
    } else if (id === 'auto_delete_local') {
      this.autoDeleteLocal = value;
    } else if (id === 'keep_favorites') {
      this.keepFavorites = value;
    } else {
      this.deleteBeforeAutoDownload = value;
    }
    hilog.info(0x0000, TAG, `pref ${id} -> ${value}`);
  }

  private onNavigateUp(): void {
    router.back();
  }

  @Builder
  PreferenceRow(pref: DeletionPref) {
    Row() {
      Column() {
        Text(pref.title)
          .fontSize(16)
          .fontColor($r('app.color.on_background'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(pref.summary)
          .fontSize(13)
          .fontColor($r('app.color.on_background'))
          .opacity(0.6)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: this.getToggleValue(pref.id) })
        .id('switchWidget')
        .accessibilityText(pref.title)
        .accessibilityDescription(pref.title)
        .onChange((value: boolean) => {
          this.setToggleValue(pref.id, value);
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .id(pref.id)
    .accessibilityText(pref.title)
    .accessibilityDescription(pref.title)
    .onClick(() => {
      this.setToggleValue(pref.id, !this.getToggleValue(pref.id));
    })
  }

  build() {
    Column() {
      // Top app bar
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_full_up'))
            .width(20)
            .height(20)
            .rotate({ angle: -90 })
            .fillColor($r('app.color.on_background'))
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .accessibilityText('Navigate up')
        .accessibilityDescription('Navigate up')
        .onClick(() => this.onNavigateUp())

        Text('Automatic deletion')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_background'))
          .margin({ left: 12 })
          .layoutWeight(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 16 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.background'))

      // Settings list
      List() {
        ForEach(this.prefs, (pref: DeletionPref) => {
          ListItem() {
            this.PreferenceRow(pref)
          }
        }, (pref: DeletionPref) => pref.id)
      }
      .id('recycler_view')
      .width('100%')
      .layoutWeight(1)
      .divider({
        strokeWidth: 0.5,
        color: $r('app.color.outline'),
        startMargin: 16,
        endMargin: 16
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
