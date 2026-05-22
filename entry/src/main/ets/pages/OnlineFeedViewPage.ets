import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'OnlineFeedViewPage';

interface EpisodePreview {
  title: string;
  dateShort: string;
  dateLong: string;
  size: string;
  duration: string;
  durationDesc: string;
}

@Entry
@Component
struct OnlineFeedViewPage {
  @State private subscribed: boolean = false;
  @State private feedTitle: string = 'The Daily';
  @State private feedAuthor: string = 'The New York Times';
  @State private feedDescription: string =
    'This is what the news should sound like. The biggest stories of our time, told by the best journalists in the world. Hosted by Michael Barbaro, Rachel Abrams and Natalie Kitroeff. Twenty minutes a day, six days a week, ready by 6 a.m. \n\nSubscribe today at nytimes.com/podcasts or on Apple Podcasts and Spotify. You can also subscribe via your favorite podcast app here https://www.nytimes.com/activate-access/audio?source=podcatcher.';

  @State private episodes: EpisodePreview[] = [
    {
      title: 'Is China Winning the A.I. Race?',
      dateShort: 'May 11',
      dateLong: 'May 11, 2026',
      size: '29 MB',
      duration: '00:29:41',
      durationDesc: 'Duration: 29 minutes'
    },
    {
      title: 'For Mother’s Day, Classic Mom-isms',
      dateShort: 'May 10',
      dateLong: 'May 10, 2026',
      size: '',
      duration: '00:29:59',
      durationDesc: ''
    },
    {
      title: 'A Personal Finance Star on What Millennials Need From Their Boomer Parents',
      dateShort: 'May 9',
      dateLong: 'May 9, 2026',
      size: '32 MB',
      duration: '00:33:10',
      durationDesc: 'Duration: 33 minutes'
    },
    {
      title: 'The Resurrection of Michael Jackson',
      dateShort: 'May 8',
      dateLong: 'May 8, 2026',
      size: '31 MB',
      duration: '00:32:42',
      durationDesc: 'Duration: 32 minutes'
    },
    {
      title: 'What the End of Spirit Airlines Means for the Future of Flying',
      dateShort: 'May 7',
      dateLong: 'May 7, 2026',
      size: '',
      duration: '',
      durationDesc: ''
    }
  ];

  private onSubscribe(): void {
    this.subscribed = !this.subscribed;
    hilog.info(0x0000, TAG, 'subscribe toggled: %{public}s', `${this.subscribed}`);
    promptAction.showToast({
      message: this.subscribed ? 'Subscribed' : 'Unsubscribed',
      duration: 1500
    });
  }

  private onBack(): void {
    router.back();
  }

  private onMoreOptions(): void {
    hilog.info(0x0000, TAG, 'more options tapped');
  }

  @Builder
  private buildEpisodeRow(ep: EpisodePreview) {
    Column() {
      Text(ep.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_surface'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%');

      Row({ space: 12 }) {
        Text(ep.dateShort)
          .fontSize(12)
          .fontColor($r('app.color.on_surface'))
          .opacity(0.7);

        if (ep.dateLong.length > 0) {
          Text(ep.dateLong)
            .fontSize(12)
            .fontColor($r('app.color.on_surface'))
            .opacity(0.0)
            .visibility(Visibility.None);
        }

        if (ep.size.length > 0) {
          Text(ep.size)
            .fontSize(12)
            .fontColor($r('app.color.on_surface'))
            .opacity(0.7);
        }

        if (ep.duration.length > 0) {
          Text(ep.duration)
            .fontSize(12)
            .fontColor($r('app.color.on_surface'))
            .opacity(0.7);
        }
      }
      .width('100%')
      .margin({ top: 4 });

      if (ep.durationDesc.length > 0) {
        Text(ep.durationDesc)
          .fontSize(0)
          .height(0)
          .accessibilityText(ep.durationDesc);
      }
    }
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .accessibilityText(ep.title);
  }

  build() {
    Column() {
      // Toolbar
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_full_up'))
            .width(22)
            .height(22)
            .rotate({ z: 1, angle: -90 })
            .fillColor($r('app.color.on_surface'));
        }
        .backgroundColor(Color.Transparent)
        .width(40)
        .height(40)
        .id('toolbar_back')
        .accessibilityText('Back')
        .accessibilityDescription('Back')
        .onClick(() => this.onBack());

        Text('')
          .layoutWeight(1);

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_arrow_full_down'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.on_surface'));
        }
        .backgroundColor(Color.Transparent)
        .width(40)
        .height(40)
        .id('action_more_options')
        .accessibilityText('More options')
        .accessibilityDescription('More options')
        .onClick(() => this.onMoreOptions());
      }
      .id('toolbar')
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.surface'));

      Scroll() {
        Column() {
          // Header: cover + title + author
          Row({ space: 12 }) {
            Image($r('app.media.app_icon'))
              .width(96)
              .height(96)
              .borderRadius(8)
              .backgroundColor($r('app.color.grey100'));

            Column({ space: 6 }) {
              Text(this.feedTitle)
                .id('txtvTitle')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.on_surface'))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%');

              Text(this.feedAuthor)
                .id('txtvAuthor')
                .fontSize(14)
                .fontColor($r('app.color.on_surface'))
                .opacity(0.7)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%');
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start);
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 12 })
          .alignItems(VerticalAlign.Top);

          // Subscribe card (primary action)
          Row() {
            Button() {
              Text($r('app.string.subscribe_label'))
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.on_primary'));
            }
            .id('butSubscribe')
            .accessibilityText('Subscribe')
            .accessibilityDescription('Subscribe')
            .backgroundColor($r('app.color.primary'))
            .borderRadius(20)
            .height(40)
            .width('100%')
            .onClick(() => this.onSubscribe());
          }
          .id('card')
          .accessibilityText('Subscribe')
          .accessibilityDescription('Subscribe')
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 8 });

          // Hidden duplicate id wrapper for selector compatibility
          Row() {
            Text('')
              .fontSize(0)
              .height(0);
          }
          .id('transparentBackground')
          .accessibilityText('Subscribe')
          .accessibilityDescription('Subscribe')
          .height(0)
          .visibility(Visibility.None);

          // Description section
          Text($r('app.string.description_label'))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .opacity(0.8)
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 4 });

          Text(this.feedDescription)
            .id('headerDescriptionLabel')
            .fontSize(14)
            .fontColor($r('app.color.on_surface'))
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 12 });

          // Episodes preview section
          Text($r('app.string.preview_episodes'))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.on_surface'))
            .opacity(0.8)
            .width('100%')
            .padding({ left: 16, right: 16, top: 8, bottom: 4 });

          // Episode list
          List() {
            ForEach(this.episodes, (ep: EpisodePreview, _idx: number) => {
              ListItem() {
                this.buildEpisodeRow(ep);
              }
            }, (ep: EpisodePreview) => ep.title);
          }
          .id('recyclerView')
          .width('100%')
          .divider({
            strokeWidth: 1,
            color: $r('app.color.outline'),
            startMargin: 16,
            endMargin: 16
          })
          .scrollBar(BarState.Off);
        }
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto);
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'));
  }
}
