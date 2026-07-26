import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG = 'MainAddPodcastPage';

@Entry
@Component
struct MainAddPodcastPage {
  @State private searchQuery: string = '';
  @State private currentTab: number = 4;
  @State private rssEntryOpen: boolean = false;
  @State private rssAddress: string = '';
  @State private rssValidationMessage: string = '';

  private onSearchSubmit(): void {
    hilog.info(0x0000, TAG, 'search submit: %{public}s', this.searchQuery);
  }

  private onAddViaUrl(): void {
    this.rssEntryOpen = true;
  }

  private onOpenFeed(): void {
    const feedUrl = this.rssAddress.trim();
    if (feedUrl.length === 0) {
      this.rssValidationMessage = 'Enter an RSS address';
      return;
    }
    this.rssValidationMessage = '';
    router.pushUrl({ url: 'pages/OnlineFeedViewPage', params: { feedUrl: feedUrl } })
      .catch((err: BusinessError) => {
        hilog.error(0x0000, TAG, 'nav OnlineFeedViewPage failed: %{public}s', err.message);
      });
  }

  private onBack(): void {
    if (this.rssEntryOpen) {
      this.rssEntryOpen = false;
      return;
    }
    router.back();
  }

  private onBottomTab(index: number, label: string): void {
    this.currentTab = index;
    hilog.info(0x0000, TAG, 'bottom tab tapped: %{public}s', label);
  }

  build() {
    Column() {
      // Top app bar with title
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_full_up'))
            .width(22)
            .height(22)
            .rotate({ z: 1, angle: -90 })
            .fillColor($r('app.color.on_surface'))
        }
        .backgroundColor(Color.Transparent)
        .width(40)
        .height(40)
        .accessibilityText('Back')
        .accessibilityDescription('Back')
        .onClick(() => this.onBack());

        Text(this.rssEntryOpen ? 'Add podcast by RSS address' : 'Add podcast')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.on_surface'))
          .layoutWeight(1)
          .margin({ left: 8 });
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.surface'));

      if (!this.rssEntryOpen) {
        Scroll() {
          Column({ space: 16 }) {
          // Search row: TextInput + search icon trigger
          Row() {
            TextInput({ placeholder: $r('app.string.search_podcast_hint'), text: this.searchQuery })
              .accessibilityText('Search podcast…')
              .accessibilityDescription('Search podcast…')
              .layoutWeight(1)
              .height(48)
              .backgroundColor($r('app.color.grey100'))
              .borderRadius(8)
              .onChange((v: string) => { this.searchQuery = v; })
              .onSubmit(() => this.onSearchSubmit());

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Image($r('app.media.ic_search'))
                .width(22)
                .height(22)
                .fillColor($r('app.color.on_surface'));
            }
            .backgroundColor(Color.Transparent)
            .width(44)
            .height(44)
            .margin({ left: 8 })
            .accessibilityText('Search podcast…')
            .accessibilityDescription('Search podcast…')
            .onClick(() => this.onSearchSubmit());
          }
          .width('100%')
          .alignItems(VerticalAlign.Center);

          // Suggestions header
          Text('Suggestions by Apple Podcasts')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .width('100%')
            .textAlign(TextAlign.Start);

          // Show suggestions button (errorRetryButton in spec)
          Button() {
            Text('Show suggestions')
              .fontSize(14)
              .fontColor($r('app.color.on_primary'));
          }
          .accessibilityText('Show suggestions')
          .accessibilityDescription('Show suggestions')
          .backgroundColor($r('app.color.primary'))
          .height(40)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            hilog.info(0x0000, TAG, 'show suggestions tapped');
          });

          // Discover more
          Button() {
            Text('Discover more »')
              .fontSize(14)
              .fontColor($r('app.color.primary'));
          }
          .accessibilityText('Discover more »')
          .accessibilityDescription('Discover more »')
          .backgroundColor(Color.Transparent)
          .height(40)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            hilog.info(0x0000, TAG, 'discover more tapped');
          });

          Divider()
            .strokeWidth(1)
            .color($r('app.color.outline'))
            .opacity(0.3);

          // Action rows: Add by RSS / Add local folder / Search Apple / Search fyyd / Search Podcast Index / Import OPML
          Row() {
            Image($r('app.media.ic_web'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Add podcast by RSS address')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Add podcast by RSS address')
          .accessibilityDescription('Add podcast by RSS address')
          .onClick(() => this.onAddViaUrl());

          Row() {
            Image($r('app.media.ic_folder'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Add local folder')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Add local folder')
          .accessibilityDescription('Add local folder')
          .onClick(() => {
            hilog.info(0x0000, TAG, 'add local folder tapped');
          });

          Row() {
            Image($r('app.media.ic_search'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Search Apple Podcasts')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Search Apple Podcasts')
          .accessibilityDescription('Search Apple Podcasts')
          .onClick(() => {
            hilog.info(0x0000, TAG, 'search itunes tapped');
          });

          Row() {
            Image($r('app.media.ic_search'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Search fyyd')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Search fyyd')
          .accessibilityDescription('Search fyyd')
          .onClick(() => {
            hilog.info(0x0000, TAG, 'search fyyd tapped');
          });

          Row() {
            Image($r('app.media.ic_search'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Search Podcast Index')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Search Podcast Index')
          .accessibilityDescription('Search Podcast Index')
          .onClick(() => {
            hilog.info(0x0000, TAG, 'search podcast index tapped');
          });

          Row() {
            Image($r('app.media.ic_download'))
              .width(24).height(24)
              .fillColor($r('app.color.on_surface'))
              .margin({ right: 16 });
            Text('Import podcast list (OPML)')
              .fontSize(16)
              .fontColor($r('app.color.on_surface'))
              .layoutWeight(1);
          }
          .width('100%')
          .height(56)
          .alignItems(VerticalAlign.Center)
          .accessibilityText('Import podcast list (OPML)')
          .onClick(() => {
            hilog.info(0x0000, TAG, 'opml import tapped');
          });
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top);

      // Bottom navigation bar
      Row() {
        BottomTab({
          label: 'Home',
          icon: $r('app.media.ic_feed'),
          accLabel: 'Home',
          selected: this.currentTab === 0,
          onTap: () => this.onBottomTab(0, 'Home')
        });
        BottomTab({
          label: 'Queue',
          icon: $r('app.media.ic_playlist_play'),
          accLabel: 'Queue',
          selected: this.currentTab === 1,
          onTap: () => this.onBottomTab(1, 'Queue')
        });
        BottomTab({
          label: 'Inbox',
          icon: $r('app.media.ic_inbox'),
          accLabel: 'Inbox',
          selected: this.currentTab === 2,
          onTap: () => this.onBottomTab(2, 'Inbox')
        });
        BottomTab({
          label: 'Subscriptions',
          icon: $r('app.media.ic_subscriptions_black'),
          accLabel: 'Subscriptions',
          selected: this.currentTab === 3,
          onTap: () => this.onBottomTab(3, 'Subscriptions')
        });
      }
      .width('100%')
      .height(64)
      .backgroundColor($r('app.color.surface'))
      .border({ width: { top: 1 }, color: $r('app.color.outline') })
      .justifyContent(FlexAlign.SpaceAround)
      .alignItems(VerticalAlign.Center);
      } else {
        Column({ space: 16 }) {
          Text('RSS address')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .width('100%');
          TextInput({ placeholder: 'https://example.org/feed.xml', text: this.rssAddress })
            .accessibilityText('RSS address')
            .accessibilityDescription('RSS address')
            .width('100%')
            .onChange((value: string) => {
              this.rssAddress = value;
              if (value.trim().length > 0) {
                this.rssValidationMessage = '';
              }
            });
          if (this.rssValidationMessage.length > 0) {
            Text(this.rssValidationMessage)
              .fontSize(14)
              .fontColor('#B3261E')
              .width('100%');
          }
          Button('Open feed')
            .width('100%')
            .onClick(() => this.onOpenFeed());
        }
        .padding({ left: 16, right: 16, top: 20 })
        .layoutWeight(1)
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'));
  }
}

@Component
struct BottomTab {
  @Prop label: string;
  @Prop icon: Resource;
  @Prop accLabel: string;
  @Prop selected: boolean;
  onTap: () => void = () => {};

  build() {
    Column({ space: 2 }) {
      Image(this.icon)
        .width(24)
        .height(24)
        .fillColor(this.selected ? $r('app.color.primary') : $r('app.color.on_surface'));
      Text(this.label)
        .fontSize(12)
        .fontColor(this.selected ? $r('app.color.primary') : $r('app.color.on_surface'));
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .accessibilityText(this.accLabel)
    .accessibilityDescription(this.accLabel)
    .onClick(() => this.onTap());
  }
}
