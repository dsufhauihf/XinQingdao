/**
 * 第二个 UIAbility：「放松空间」
 * 负责白噪音、呼吸训练、心理知识等放松类页面；
 * 启动时通过 Want.parameters 接收主 Ability 传来的当前心情。
 */
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN: number = 0x0000;
const TAG: string = 'XinQingDao';

export default class RelaxAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onCreate');
    this.applyWantParams(want);
  }

  /** Ability 已存在时再次被 startAbility 拉起，会回调 onNewWant，这里同样刷新心情参数 */
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onNewWant');
    this.applyWantParams(want);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/RelaxIndex', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load RelaxIndex. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading RelaxIndex.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'RelaxAbility onBackground');
  }

  /** 解析 Want 参数中的 mood，并写入 AppStorage 供页面通过 @StorageLink 读取 */
  private applyWantParams(want: Want): void {
    let mood: string = '平静';
    let from: string = '';
    if (want.parameters) {
      const params = want.parameters as Record<string, Object>;
      const moodValue = params['mood'];
      if (moodValue !== undefined && moodValue !== null) {
        mood = moodValue as string;
      }
      const fromValue = params['from'];
      if (fromValue !== undefined && fromValue !== null) {
        from = fromValue as string;
      }
    }
    hilog.info(DOMAIN, TAG, 'RelaxAbility 收到 Want 参数 mood=%{public}s from=%{public}s', mood, from);
    AppStorage.setOrCreate('relaxMood', mood);
    AppStorage.setOrCreate('relaxFrom', from);
  }
}
