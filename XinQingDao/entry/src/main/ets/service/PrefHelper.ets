/**
 * 首选项（Preferences）封装：保存用户设置，重启应用后自动恢复
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/** 用户设置模型 */
export class AppSettings {
  /** 昵称 */
  nickname: string = '岛民小伙伴';
  /** 是否在首页展示每日贴士 */
  dailyTip: boolean = true;
  /** 呼吸训练轮数（1-6） */
  breathRounds: number = 4;
  /** 默认心情（用于放松空间未接收到情绪参数时） */
  defaultMood: string = '平静';
  /** 减少动画效果（呼吸训练等页面生效） */
  reduceMotion: boolean = false;
}

const PREF_NAME: string = 'xinqingdao_settings';

export class PrefHelper {
  private static pref: preferences.Preferences | null = null;
  private static initPromise: Promise<void> | null = null;

  static init(context: common.UIAbilityContext): Promise<void> {
    if (PrefHelper.pref !== null) {
      return Promise.resolve();
    }
    if (PrefHelper.initPromise === null) {
      PrefHelper.initPromise = PrefHelper.doInit(context);
    }
    return PrefHelper.initPromise;
  }

  private static async doInit(context: common.UIAbilityContext): Promise<void> {
    try {
      PrefHelper.pref = await preferences.getPreferences(context, PREF_NAME);
    } catch (err) {
      PrefHelper.initPromise = null;
      throw new Error('首选项初始化失败：' + JSON.stringify(err));
    }
  }

  /** 读取全部设置，没有保存过则返回默认值 */
  static async load(): Promise<AppSettings> {
    const settings = new AppSettings();
    if (PrefHelper.pref === null) {
      return settings;
    }
    settings.nickname = await PrefHelper.pref.get('nickname', settings.nickname) as string;
    settings.dailyTip = await PrefHelper.pref.get('dailyTip', settings.dailyTip) as boolean;
    settings.breathRounds = await PrefHelper.pref.get('breathRounds', settings.breathRounds) as number;
    settings.defaultMood = await PrefHelper.pref.get('defaultMood', settings.defaultMood) as string;
    settings.reduceMotion = await PrefHelper.pref.get('reduceMotion', settings.reduceMotion) as boolean;
    return settings;
  }

  /** 保存全部设置并落盘（flush） */
  static async save(settings: AppSettings): Promise<void> {
    if (PrefHelper.pref === null) {
      throw new Error('首选项尚未初始化');
    }
    await PrefHelper.pref.put('nickname', settings.nickname);
    await PrefHelper.pref.put('dailyTip', settings.dailyTip);
    await PrefHelper.pref.put('breathRounds', settings.breathRounds);
    await PrefHelper.pref.put('defaultMood', settings.defaultMood);
    await PrefHelper.pref.put('reduceMotion', settings.reduceMotion);
    await PrefHelper.pref.flush();
  }
}
