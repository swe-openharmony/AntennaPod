import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'PrefPlaybackPage';

interface ToggleRowSpec {
  id: string;
  title: string;
  summary: string;
}

interface ActionRowSpec {
  id: string;
  title: string;
  summary: string;
}

@Entry
@Component
struct PrefPlaybackPage {
  @State private pauseOnDisconnect: boolean = true;
  @State private pauseForInterruptions: boolean = false;

  private interruptionToggles: ToggleRowSpec[] = [
    {
      id: 'pref_pause_on_headset_disconnect',
      title: 'Headphones or Bluetooth disconnect',
      summary: 'Pause playback when headphones or Bluetooth devices get disconnected'
    },
    {
      id: 'pref_pause_for_focus_loss',
      title: 'Pause for interruptions',
      summary: 'Pause playback instead of lowering volume when another app wants to play sounds'
    }
  ];

  private controlActions: ActionRowSpec[] = [
    {
      id: 'pref_fast_forward_skip_time',
      title: 'Fast-forward skip time',
      summary: 'Customize the number of seconds to jump forward when the fast-forward button is clicked'
    },
    {
      id: 'pref_rewind_skip_time',
      title: 'Rewind skip time',
      summary: 'Customize the number of seconds to jump backwards when the rewind button is clicked'
    },
    {
      id: 'pref_playback_speed',
      title: 'Playback speed',
      summary: 'Customize the speeds available for variable speed playback'
    }
  ];

  private hardwareActions: ActionRowSpec[] = [
    {
      id: 'pref_hardware_forward_button',
      title: 'Forward button',
      summary: 'Customize the forward button behavior'
    },
    {
      id: 'pref_hardware_previous_button',
      title: 'Previous button',
      summary: 'Customize the previous button behavior'
    }
  ];

  private getToggleValue(id: string): boolean {
    if (id === 'pref_pause_on_headset_disconnect') {
      return this.pauseOnDisconnect;
    }
    return this.pauseForInterruptions;
  }

  private setToggleValue(id: string, value: boolean): void {
    if (id === 'pref_pause_on_headset_disconnect') {
      this.pauseOnDisconnect = value;
    } else {
      this.pauseForInterruptions = value;
    }
    hilog.info(0x0000, TAG, `toggle ${id} -> ${value}`);
  }

  private onNavigateUp(): void {
    router.back();
  }

  private onActionRowClick(id: string): void {
    hilog.info(0x0000, TAG, `action row ${id} clicked`);
  }

  @Builder
  SectionHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor($r('app.color.primary'))
      .fontWeight(FontWeight.Medium)
      .width('100%')
      .textAlign(TextAlign.Start)
      .padding({ left: 16, right: 16, top: 18, bottom: 8 })
  }

  @Builder
  ToggleRow(spec: ToggleRowSpec) {
    Row() {
      Column() {
        Text(spec.title)
          .fontSize(16)
          .fontColor($r('app.color.on_background'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(spec.summary)
          .fontSize(13)
          .fontColor($r('app.color.on_background'))
          .opacity(0.6)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Toggle({ type: ToggleType.Switch, isOn: this.getToggleValue(spec.id) })
        .id('switchWidget')
        .accessibilityText(spec.title)
        .accessibilityDescription(spec.title)
        .onChange((value: boolean) => {
          this.setToggleValue(spec.id, value);
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .id(spec.id)
    .accessibilityText(spec.title)
    .accessibilityDescription(spec.title)
    .onClick(() => {
      this.setToggleValue(spec.id, !this.getToggleValue(spec.id));
    })
  }

  @Builder
  ActionRow(spec: ActionRowSpec) {
    Row() {
      Column() {
        Text(spec.title)
          .fontSize(16)
          .fontColor($r('app.color.on_background'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)
        Text(spec.summary)
          .fontSize(13)
          .fontColor($r('app.color.on_background'))
          .opacity(0.6)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .id(spec.id)
    .accessibilityText(spec.title)
    .accessibilityDescription(spec.title)
    .onClick(() => {
      this.onActionRowClick(spec.id);
    })
  }

  build() {
    Column() {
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

        Text('Playback')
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

      List() {
        ListItem() {
          this.SectionHeader('Interruptions')
        }

        ForEach(this.interruptionToggles, (spec: ToggleRowSpec) => {
          ListItem() {
            this.ToggleRow(spec)
          }
        }, (spec: ToggleRowSpec) => spec.id)

        ListItem() {
          this.SectionHeader('Playback control')
        }

        ForEach(this.controlActions, (spec: ActionRowSpec) => {
          ListItem() {
            this.ActionRow(spec)
          }
        }, (spec: ActionRowSpec) => spec.id)

        ListItem() {
          this.SectionHeader('Reassign hardware buttons')
        }

        ForEach(this.hardwareActions, (spec: ActionRowSpec) => {
          ListItem() {
            this.ActionRow(spec)
          }
        }, (spec: ActionRowSpec) => spec.id)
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
