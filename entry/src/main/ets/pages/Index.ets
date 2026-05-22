// ====================================================================
// Page: Index (AntennaPod L0 Home — Home dashboard)
// Android baseline: D:/OH-Appforge/_doc_screenshots_v2/AntennaPod/L0_home.png
// Layout contract:
//   - Top cyan strip → "Home" title row (white bg)
//   - Section "Continue listening" + right-link "Queue »"
//       → 2 horizontal cards (placeholder art + title + date)
//   - Section "See what's new"  + "Inbox »"  (description text)
//   - Section "Get surprised"   + "Episodes »"
//   - Section "Check your classics" + "Subscriptions »" → 3 empty square cards
//   - Section "Manage downloads" + "Downloads »"
//   - Bottom nav 5 tabs: Home | Queue | Inbox | Subscriptions | More
// Navigation:
//   - "Queue »" link OR "Queue" bottom tab → MainQueuePage
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'AntennaPodIndex';

interface ContinueCard {
  title: string;
  date: string;
}
interface ClassicCard {
  title: string;
}
interface BottomTab {
  id: string;
  label: string;
  glyph: string;
}
interface HomeFile {
  continueListening: ContinueCard[];
  classics: ClassicCard[];
}

@Entry
@Component
struct Index {
  @State private continueList: ContinueCard[] = [];
  @State private classicsList: ClassicCard[] = [];
  @State private currentTab: string = 'home';

  private tabs: BottomTab[] = [
    { id: 'home',          label: 'Home',          glyph: '🏠' },
    { id: 'queue',         label: 'Queue',         glyph: '☰' },
    { id: 'inbox',         label: 'Inbox',         glyph: '📥' },
    { id: 'subscriptions', label: 'Subscriptions', glyph: '📡' },
    { id: 'more',          label: 'More',          glyph: '⋯' },
  ];

  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'AntennaPod L0 home mounted');
    this.loadHome();
  }

  private async loadHome(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<HomeFile>(this, 'mock_home.json');
      this.continueList = data.continueListening;
      this.classicsList = data.classics ?? [];
    } catch (e) {
      hilog.error(0x0000, TAG, 'load mock_home failed: %{public}s', String(e));
      this.continueList = [
        { title: 'Today: Election Update', date: 'Apr 30, 2025' },
        { title: 'Apple WWDC Recap',       date: 'Apr 30, 2025' },
      ];
      this.classicsList = [
        { title: 'The Daily' },
        { title: 'Tech Weekly' },
        { title: 'Science Hour' },
      ];
    }
  }

  private openQueue(): void {
    hilog.info(0x0000, TAG, 'navigate → MainQueuePage');
    router.pushUrl({ url: 'pages/MainQueuePage' });
  }

  private onTabTap(tab: BottomTab): void {
    this.currentTab = tab.id;
    if (tab.id === 'queue') {
      this.openQueue();
    } else {
      console.info(`TODO: tab ${tab.id}`);
    }
  }

  @Builder
  private CyanStrip() {
    Row().width('100%').height(40).backgroundColor('#26C6DA');
  }

  @Builder
  private HomeTitle() {
    Row() {
      Text('Home').fontSize(24).fontWeight(FontWeight.Normal).fontColor('#1F1F1F')
        .margin({ left: 16 }).layoutWeight(1);
      Text('🔍').fontSize(20).fontColor('#1F1F1F')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onClick(() => console.info('TODO: search'));
      Text('⋮').fontSize(20).fontColor('#1F1F1F')
        .padding({ left: 12, right: 16, top: 8, bottom: 8 })
        .onClick(() => console.info('TODO: more options'));
    }
    .width('100%').height(64).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  private SectionHeader(title: string, link: string, onLinkTap: () => void) {
    Row() {
      Text(title).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').layoutWeight(1);
      Text(link).fontSize(14).fontColor('#1E88E5').onClick(onLinkTap);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 8 });
  }

  @Builder
  private ContinueCardItem(card: ContinueCard) {
    Column() {
      Column().width('100%').height(96).backgroundColor('#F2F2F2');
      Text(card.title).fontSize(13).fontWeight(FontWeight.Bold).fontColor('#1F1F1F')
        .padding({ left: 8, right: 8, top: 8 });
      Text(card.date).fontSize(11).fontColor('#777777')
        .padding({ left: 8, right: 8, bottom: 8 });
    }
    .width(140).height(160)
    .borderColor('#CCCCCC').borderWidth(1).borderRadius(6)
    .margin({ left: 16 })
    .onClick(() => console.info(`TODO: open episode ${card.title}`));
  }

  @Builder
  private ContinueRow() {
    Row() {
      ForEach(this.continueList, (c: ContinueCard) => {
        this.ContinueCardItem(c);
      }, (c: ContinueCard) => c.title);
    }
    .width('100%')
    .padding({ bottom: 8 });
  }

  @Builder
  private TextBlock(text: string) {
    Text(text).fontSize(13).fontColor('#1F1F1F').padding({ left: 16, right: 16, bottom: 8 });
  }

  @Builder
  private ClassicCover(card: ClassicCard) {
    Column()
      .width(96).height(96)
      .borderColor('#CCCCCC').borderWidth(1).borderRadius(4)
      .onClick(() => console.info(`TODO: open classic ${card.title}`));
  }

  @Builder
  private ClassicsRow() {
    Row({ space: 8 }) {
      ForEach(this.classicsList, (c: ClassicCard) => {
        this.ClassicCover(c);
      }, (c: ClassicCard) => c.title);
    }
    .padding({ left: 16, right: 16, bottom: 16 });
  }

  @Builder
  private BottomNav() {
    Row() {
      ForEach(this.tabs, (tab: BottomTab) => {
        Column() {
          Text(tab.glyph).fontSize(18)
            .fontColor(this.currentTab === tab.id ? '#1E88E5' : '#555555');
          Text(tab.label).fontSize(11)
            .fontColor(this.currentTab === tab.id ? '#1E88E5' : '#555555')
            .margin({ top: 2 });
        }
        .layoutWeight(1).height(56).justifyContent(FlexAlign.Center)
        .onClick(() => this.onTabTap(tab));
      }, (tab: BottomTab) => tab.id);
    }
    .width('100%').height(60).backgroundColor('#FFFFFF');
  }

  build() {
    Column() {
      this.CyanStrip();
      this.HomeTitle();
      Scroll() {
        Column() {
          this.SectionHeader('Continue listening', 'Queue »', () => this.openQueue());
          this.ContinueRow();
          this.SectionHeader('See what\'s new', 'Inbox »', () => console.info('TODO: inbox'));
          this.TextBlock('New episodes will show up here. You can then decide whether you are interested in them.');
          this.SectionHeader('Get surprised', 'Episodes »', () => console.info('TODO: episodes'));
          this.TextBlock('You already played all recent episodes. Nothing to be surprised here ;)');
          this.SectionHeader('Check your classics', 'Subscriptions »', () => console.info('TODO: subscriptions'));
          this.ClassicsRow();
          this.SectionHeader('Manage downloads', 'Downloads »', () => console.info('TODO: downloads'));
        }
        .width('100%');
      }
      .layoutWeight(1).width('100%');
      this.BottomNav();
    }
    .width('100%').height('100%').backgroundColor('#FFFFFF');
  }
}
