import { router } from '@kit.ArkUI';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
const TAG = 'EpisodeLifecycle';
const STORE = 'antpod_episode_lifecycle';

interface EpisodeItem {
  title: string;
  date: string;
  declaredDuration: string;
  description: string;
}

@Entry
@Component
struct OnlineFeedViewPage {
  @State private feedUrl: string = '';
  @State private loaded: boolean = false;
  @State private subscribed: boolean = false;
  @State private selectedTitle: string = '';
  @State private downloaded: boolean = false;
  @State private played: boolean = false;
  @State private playedOnly: boolean = false;
  @State private filterOpen: boolean = false;
  @State private deleteOpen: boolean = false;
  @State private confirmDelete: boolean = false;
  @State private status: string = '';

  private episodes: EpisodeItem[] = [
    { title: 'Lifecycle Delta', date: 'Date unavailable', declaredDuration: '--:--', description: 'Description unavailable.' },
    { title: 'Lifecycle Charlie', date: 'Date unavailable', declaredDuration: '--:--', description: 'Description unavailable.' },
    { title: 'Lifecycle Bravo', date: 'Date unavailable', declaredDuration: '--:--', description: 'Description unavailable.' },
    { title: 'Lifecycle Alpha', date: 'Date unavailable', declaredDuration: '--:--', description: 'Description unavailable.' }
  ];

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    const routedUrl = params ? params['feedUrl'] : undefined;
    if (typeof routedUrl === 'string') {
      this.feedUrl = routedUrl;
    }
    this.restore().then(() => {
    });
  }

  private async store(): Promise<preferences.Preferences> {
    return await preferences.getPreferences(getContext(this) as common.UIAbilityContext, { name: STORE });
  }

  private async restore(): Promise<void> {
    try {
      const store = await this.store();
      this.subscribed = await store.get('subscribed', false) as boolean;
      this.downloaded = await store.get('downloaded', false) as boolean;
      this.played = await store.get('played', false) as boolean;
      this.playedOnly = await store.get('playedOnly', false) as boolean;
      this.loaded = this.subscribed;
    } catch (error) {
      hilog.error(0x0000, TAG, 'restore failed: %{public}s', String(error));
    }
  }

  private async persist(): Promise<void> {
    const store = await this.store();
    await store.put('subscribed', this.subscribed);
    await store.put('downloaded', this.downloaded);
    await store.put('played', this.played);
    await store.put('playedOnly', this.playedOnly);
    await store.flush();
  }

  private loadFixture(): void {
    // Base shell deliberately preserves the route and stable controls while
    // omitting feed retrieval and metadata binding.
    this.loaded = true;
    this.status = '';
  }

  private subscribe(): void {
    // Preserve the navigation shell and a non-authoritative restart placeholder.
    this.subscribed = true;
    this.status = 'Subscribed';
    this.persist();
  }

  private downloadAlpha(): void {
    // UI shell only: download and persistence intentionally excised.
  }

  private markPlayed(): void {
    // UI shell only: played-state mutation intentionally excised.
  }

  private applyPlayedFilter(): void {
    // Preserve navigation out of the dialog, but omit filtering and persistence.
    this.filterOpen = false;
  }

  private deleteSubscription(): void {
    // Preserve the destructive confirmation shell, but omit deletion/persistence.
    this.confirmDelete = false;
    this.deleteOpen = false;
  }

  @Builder
  private Toolbar() {
    Row() {
      Button('Back')
        .id('toolbar_back')
        .backgroundColor(Color.Transparent)
        .fontColor($r('app.color.on_surface'))
        .onClick(() => router.back());
      Text(this.selectedTitle.length > 0 ? this.selectedTitle : 'Add podcast by RSS address')
        .fontSize(19)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(1);
      if (this.subscribed && this.selectedTitle.length === 0) {
        Button('Filter')
          .id('feed_filter')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .onClick(() => { this.filterOpen = true; });
        Button('More options')
          .id('feed_more')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .onClick(() => { this.deleteOpen = true; });
      }
    }
    .width('100%')
    .height(58)
    .padding({ left: 4, right: 4 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.surface'));
  }

  @Builder
  private FixtureEntry() {
    Column({ space: 12 }) {
      Text('RSS address').fontSize(16).fontWeight(FontWeight.Medium).width('100%');
      TextInput({ placeholder: 'https://example.org/feed.xml', text: this.feedUrl })
        .id('rss_address')
        .accessibilityText('RSS address')
        .onChange((value: string) => { this.feedUrl = value; });
      Button('Open feed')
        .id('open_feed')
        .width('100%')
        .onClick(() => this.loadFixture());
      if (this.status.length > 0) {
        Text(this.status).id('fixture_status').fontColor('#B3261E').width('100%');
      }
    }
    .padding(20)
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  @Builder
  private EpisodeRow(episode: EpisodeItem) {
    Column({ space: 4 }) {
      Text(episode.title).fontSize(16).fontWeight(FontWeight.Medium).width('100%');
      Text(episode.date).fontSize(13).fontColor('#666666').width('100%');
      Text(episode.declaredDuration).fontSize(13).fontColor('#666666').width('100%');
      if (episode.title === 'Lifecycle Alpha' && this.played) {
        Text('Played').fontSize(13).fontColor($r('app.color.primary')).width('100%');
      }
    }
    .id(`episode_${episode.title}`)
    .accessibilityText(`${episode.title}${episode.title === 'Lifecycle Alpha' && this.played ? '. Played' : ''}`)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .onClick(() => { this.selectedTitle = episode.title; });
  }

  @Builder
  private Feed() {
    Column() {
      Scroll() {
        Column({ space: 8 }) {
          Text('Lifecycle Authority Podcast').id('txtvTitle').fontSize(24).fontWeight(FontWeight.Bold).width('100%');
          Text('Authority Fixture Author').id('txtvAuthor').fontSize(15).fontColor('#666666').width('100%');
          Text(this.subscribed ? 'Feed description unavailable.' :
            'A deterministic local-feed authority fixture for episode lifecycle behavior.')
            .id('headerDescriptionLabel').fontSize(14).width('100%');
          if (!this.subscribed) {
            Button('Subscribe').id('butSubscribe').width('100%').onClick(() => this.subscribe());
          } else {
            Text('Subscribed').id('subscription_state').fontColor($r('app.color.primary')).width('100%');
          }
          if (this.playedOnly) {
            Text('Played filter').id('active_filter').fontWeight(FontWeight.Medium).width('100%');
            if (this.played) {
              this.EpisodeRow(this.episodes[3]);
            } else {
              Text('No episodes').width('100%');
            }
          } else {
            ForEach(this.episodes, (episode: EpisodeItem) => {
              this.EpisodeRow(episode);
            }, (episode: EpisodeItem) => `${episode.title}|${this.played}`);
          }
        }
        .padding(16)
        .width('100%')
        .alignItems(HorizontalAlign.Start);
      }
      .layoutWeight(1)
      .width('100%');
      if (this.status.length > 0) {
        Text(this.status).id('lifecycle_status').fontSize(13).padding(8).width('100%').textAlign(TextAlign.Center);
      }
    }
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  private EpisodeDetail() {
    Scroll() {
      Column({ space: 14 }) {
        Text('Lifecycle Authority Podcast').fontSize(14).fontColor('#666666').width('100%');
        Text('Lifecycle Alpha').fontSize(25).fontWeight(FontWeight.Bold).width('100%');
        Text(this.episodes[3].date).width('100%');
        Text(this.downloaded ? '00:00:30' : this.episodes[3].declaredDuration).id('episode_duration').width('100%');
        Text(this.episodes[3].description).id('episode_description').fontSize(15).width('100%');
        Row({ space: 12 }) {
          Button(this.downloaded ? 'Play' : 'Stream').id('stream_play');
          Button(this.downloaded ? 'Delete' : 'Download')
            .id('download_delete')
            .onClick(() => {
              if (!this.downloaded) {
                this.downloadAlpha();
              }
            });
        }
        .width('100%');
        Button(this.played ? 'Mark as unplayed' : 'Mark as played')
          .id('played_action')
          .width('100%')
          .onClick(() => this.markPlayed());
        Button('Back to feed').id('detail_back').width('100%').onClick(() => { this.selectedTitle = ''; });
      }
      .padding(20)
      .width('100%')
      .alignItems(HorizontalAlign.Start);
    }
    .layoutWeight(1)
    .width('100%');
  }

  @Builder
  private FilterSheet() {
    Column({ space: 12 }) {
      Text('Filter episodes').fontSize(20).fontWeight(FontWeight.Bold).width('100%');
      Text('Played').id('played_filter_choice').fontSize(17).padding(12).width('100%').onClick(() => this.applyPlayedFilter());
      Button('Cancel').width('100%').onClick(() => { this.filterOpen = false; });
    }
    .padding(20)
    .width('92%')
    .backgroundColor(Color.White)
    .borderRadius(16);
  }

  @Builder
  private DeleteSheet() {
    Column({ space: 10 }) {
      Text('Lifecycle Authority Podcast').fontSize(20).fontWeight(FontWeight.Bold).width('100%');
      Text('Delete / archive').fontSize(17).width('100%');
      Text('Delete removes the subscription, episodes, downloads, and playback history.').fontSize(14).width('100%');
      Text('Archive removes the subscription but keeps downloaded episodes.').fontSize(14).width('100%');
      Button('Cancel').id('delete_cancel').width('100%').onClick(() => { this.deleteOpen = false; });
      Button('Archive').id('archive_action').width('100%');
      Button('Delete').id('delete_action').width('100%').onClick(() => { this.confirmDelete = true; });
      if (this.confirmDelete) {
        Text('Delete subscription?').fontSize(18).fontWeight(FontWeight.Bold).width('100%');
        Text('This cannot be undone.').width('100%');
        Button('Confirm Delete').id('confirm_delete').width('100%').onClick(() => this.deleteSubscription());
      }
    }
    .padding(20)
    .width('92%')
    .backgroundColor(Color.White)
    .borderRadius(16);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.Toolbar();
        if (!this.loaded) {
          this.FixtureEntry();
        } else if (this.selectedTitle.length > 0) {
          this.EpisodeDetail();
        } else {
          this.Feed();
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background'));

      if (this.filterOpen) {
        Column() { this.FilterSheet(); }
          .width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .backgroundColor('#66000000');
      }
      if (this.deleteOpen) {
        Column() { this.DeleteSheet(); }
          .width('100%').height('100%').justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .backgroundColor('#66000000');
      }
    }
    .width('100%')
    .height('100%');
  }
}
