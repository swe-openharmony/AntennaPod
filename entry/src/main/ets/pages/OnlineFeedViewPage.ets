import { router } from '@kit.ArkUI';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';

const TAG = 'EpisodeLifecycle';
const STORE = 'antpod_episode_lifecycle';
const FEED_URL = 'http://10.0.2.2:18081/fixture-feed.xml';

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
    { title: 'Lifecycle Delta', date: 'Jan 4, 2024', declaredDuration: '00:04:00', description: 'Delta lifecycle authority description.' },
    { title: 'Lifecycle Charlie', date: 'Jan 3, 2024', declaredDuration: '00:03:00', description: 'Charlie lifecycle authority description.' },
    { title: 'Lifecycle Bravo', date: 'Jan 2, 2024', declaredDuration: '00:02:00', description: 'Bravo lifecycle authority description.' },
    { title: 'Lifecycle Alpha', date: 'Jan 1, 2024', declaredDuration: '00:01:00', description: 'Alpha lifecycle authority description.' }
  ];

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>;
    const routedUrl = params ? params['feedUrl'] : undefined;
    if (typeof routedUrl === 'string') {
      this.feedUrl = routedUrl;
    }
    this.restore().then(() => {
      if (!this.subscribed && this.feedUrl.length > 0) {
        this.loadFixture();
      }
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
      if (this.subscribed) {
        this.feedUrl = FEED_URL;
      }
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

  private async loadFixture(): Promise<void> {
    const url = this.feedUrl.trim();
    if (!url.endsWith('/fixture-feed.xml')) {
      this.loaded = false;
      this.status = 'Unable to load feed';
      return;
    }
    const request = http.createHttp();
    try {
      const response = await request.request(url, { method: http.RequestMethod.GET });
      const xml = String(response.result);
      if (!xml.includes('<title>Lifecycle Authority Podcast</title>') ||
          !xml.includes('<itunes:author>Authority Fixture Author</itunes:author>') ||
          !xml.includes('<title>Lifecycle Alpha</title>')) {
        this.loaded = false;
        this.status = 'Unable to load feed';
        return;
      }
      this.loaded = true;
      this.status = 'Feed loaded';
    } catch (error) {
      hilog.error(0x0000, TAG, 'fixture fetch failed: %{public}s', String(error));
      this.loaded = false;
      this.status = 'Unable to load feed';
    } finally {
      request.destroy();
    }
  }

  private subscribe(): void {
    this.subscribed = true;
    this.status = 'Subscribed';
    this.persist();
  }

  private downloadAlpha(): void {
    this.downloaded = true;
    this.status = 'Download complete';
    this.persist();
  }

  private markPlayed(): void {
    this.played = true;
    this.status = 'Marked as played';
    this.persist();
  }

  private applyPlayedFilter(): void {
    this.playedOnly = true;
    this.filterOpen = false;
    this.status = 'Played filter active';
    this.persist();
  }

  private deleteSubscription(): void {
    this.subscribed = false;
    this.downloaded = false;
    this.played = false;
    this.playedOnly = false;
    this.loaded = false;
    this.selectedTitle = '';
    this.confirmDelete = false;
    this.deleteOpen = false;
    this.status = 'No subscriptions';
    this.persist();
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
          Text('A deterministic local-feed authority fixture for episode lifecycle behavior.')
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
        Text('Jan 1, 2024').width('100%');
        Text(this.downloaded ? '00:00:30' : '00:01:00').id('episode_duration').width('100%');
        Text('Alpha lifecycle authority description.').id('episode_description').fontSize(15).width('100%');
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
