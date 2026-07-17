import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'PreferenceRootPage';

interface PrefEntry {
  id: string;
  title: string;
  summary: string;
  iconKey: string;
  routeUrl?: string;
}

@Entry
@Component
struct PreferenceRootPage {
  @State private searchQuery: string = '';

  private entries: PrefEntry[] = [
    {
      id: 'pref_user_interface',
      title: 'User interface',
      summary: 'Appearance, subscriptions, lockscreen',
      iconKey: 'ic_settings',
      routeUrl: 'pages/PrefUserInterfacePage'
    },
    {
      id: 'pref_playback',
      title: 'Playback',
      summary: 'Headphone controls, Skip intervals, Queue',
      iconKey: 'ic_play_24dp',
      routeUrl: 'pages/PrefPlaybackPage'
    },
    {
      id: 'pref_downloads',
      title: 'Downloads',
      summary: 'Update interval, Mobile data, Automatic download, Automatic deletion',
      iconKey: 'ic_download',
      routeUrl: 'pages/PrefDownloadsPage'
    },
    {
      id: 'pref_synchronization',
      title: 'Synchronization',
      summary: 'Synchronize with other devices',
      iconKey: 'ic_refresh',
      routeUrl: ''
    },
    {
      id: 'pref_import_export',
      title: 'Backup & restore',
      summary: 'Move subscriptions and queue to another device',
      iconKey: 'ic_folder',
      routeUrl: 'pages/PrefImportExportPage'
    },
    {
      id: 'pref_notifications',
      title: 'Notifications',
      summary: '',
      iconKey: 'ic_notifications',
      routeUrl: ''
    }
  ];

  private projectEntries: PrefEntry[] = [
    {
      id: 'pref_documentation',
      title: 'Documentation & support',
      summary: '',
      iconKey: 'ic_info',
      routeUrl: ''
    },
    {
      id: 'pref_user_forum',
      title: 'User forum',
      summary: '',
      iconKey: 'ic_chat',
      routeUrl: ''
    },
    {
      id: 'pref_contribute',
      title: 'Contribute',
      summary: '',
      iconKey: 'ic_star',
      routeUrl: ''
    }
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'aboutToAppear');
  }

  private onBackClick(): void {
    router.back();
  }

  private onDevBannerClick(): void {
    hilog.info(0x0000, TAG, 'dev banner tapped');
  }

  private onEntryClick(entry: PrefEntry): void {
    if (entry.routeUrl && entry.routeUrl.length > 0) {
      router.pushUrl({ url: entry.routeUrl })
        .catch((err: BusinessError) => {
          hilog.error(0x0000, TAG, `nav to ${entry.routeUrl} failed: ${err.message}`);
        });
    } else {
      hilog.info(0x0000, TAG, `tap ${entry.id} (no route wired)`);
    }
  }

  private resolveIcon(key: string): Resource {
    switch (key) {
      case 'ic_settings': return $r('app.media.ic_settings');
      case 'ic_play_24dp': return $r('app.media.ic_play_24dp');
      case 'ic_download': return $r('app.media.ic_download');
      case 'ic_refresh': return $r('app.media.ic_refresh');
      case 'ic_folder': return $r('app.media.ic_folder');
      case 'ic_notifications': return $r('app.media.ic_notifications');
      case 'ic_info': return $r('app.media.ic_info');
      case 'ic_chat': return $r('app.media.ic_chat');
      case 'ic_star': return $r('app.media.ic_star');
      default: return $r('app.media.ic_settings');
    }
  }

  @Builder
  private TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r('app.media.ic_arrow_down'))
          .width(20)
          .height(20)
          .rotate({ angle: 90 })
          .fillColor($r('app.color.on_surface'))
      }
      .width(40)
      .height(40)
      .backgroundColor(Color.Transparent)
      .accessibilityText('Navigate up')
      .accessibilityDescription('Navigate up')
      .onClick(() => this.onBackClick())

      Text('Settings')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .margin({ left: 16 })
        .layoutWeight(1)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
    .backgroundColor($r('app.color.surface'))
  }

  @Builder
  private DevBanner() {
    Row() {
      Text('This is a development version of AntennaPod and not meant for daily use')
        .fontSize(13)
        .fontColor($r('app.color.on_background'))
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor($r('app.color.feed_text_bg'))
    .onClick(() => this.onDevBannerClick())
  }

  @Builder
  private SearchCard() {
    Row() {
      Image($r('app.media.ic_search'))
        .width(20)
        .height(20)
        .fillColor($r('app.color.on_surface'))
        .margin({ right: 12 })
        .accessibilityText('Search…')
        .accessibilityDescription('Search…')
      TextInput({ placeholder: 'Search…', text: this.searchQuery })
        .id('search')
        .accessibilityText('Search…')
        .accessibilityDescription('Search…')
        .placeholderColor($r('app.color.on_background'))
        .fontSize(15)
        .backgroundColor(Color.Transparent)
        .borderRadius(0)
        .layoutWeight(1)
        .onChange((v: string) => {
          this.searchQuery = v;
        })
    }
    .id('search_card')
    .accessibilityText('Search…')
    .accessibilityDescription('Search…')
    .width('100%')
    .height(48)
    .padding({ left: 16, right: 16 })
    .margin({ left: 12, right: 12, top: 12, bottom: 4 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .border({ width: 1, color: $r('app.color.outline') })
  }

  @Builder
  private PrefRow(entry: PrefEntry) {
    Row() {
      Image(this.resolveIcon(entry.iconKey))
        .width(24)
        .height(24)
        .fillColor($r('app.color.on_surface'))
        .margin({ right: 24 })
      Column() {
        Text(entry.title)
          .fontSize(16)
          .fontColor($r('app.color.on_surface'))
          .width('100%')
        if (entry.summary.length > 0) {
          Text(entry.summary)
            .fontSize(13)
            .fontColor($r('app.color.on_background'))
            .opacity(0.7)
            .margin({ top: 2 })
            .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .id(entry.id)
    .accessibilityText(entry.title)
    .accessibilityDescription(entry.title)
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => this.onEntryClick(entry))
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

  build() {
    Column() {
      this.TopBar()

      Scroll() {
        Column() {
          this.DevBanner()
          this.SearchCard()

          ForEach(this.entries, (item: PrefEntry) => {
            this.PrefRow(item)
          }, (item: PrefEntry) => item.id)

          this.SectionHeader('Project')

          ForEach(this.projectEntries, (item: PrefEntry) => {
            this.PrefRow(item)
          }, (item: PrefEntry) => item.id)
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
