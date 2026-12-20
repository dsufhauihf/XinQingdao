/**
 * 全局常量：事件 ID、Mock 接口地址、页面路由等
 */
export class Constants {
  /** 应用包名（与 AppScope/app.json5 保持一致） */
  static readonly BUNDLE_NAME: string = 'com.xinqingdao.app';
  /** 主 UIAbility 名称 */
  static readonly ENTRY_ABILITY: string = 'EntryAbility';
  /** 放松空间 UIAbility 名称 */
  static readonly RELAX_ABILITY: string = 'RelaxAbility';

  /** 本地 Mock 服务器地址：模拟器访问宿主机使用 10.0.2.2；
   *  若你的模拟器/真机环境不通，改成电脑局域网 IP，例如 http://192.168.1.100:8765 */
  static readonly MOCK_BASE_URL: string = 'http://10.0.2.2:8765';

  /** Emitter 事件 ID：情绪打卡保存成功（MainAbility -> RelaxAbility / Index） */
  static readonly EVENT_MOOD_SAVED: number = 1001;
  /** Emitter 事件 ID：呼吸训练完成（RelaxAbility -> MainAbility / RelaxIndex） */
  static readonly EVENT_BREATH_DONE: number = 1002;
  /** Emitter 事件 ID：记录被修改或删除（用于列表刷新） */
  static readonly EVENT_RECORD_CHANGED: number = 1003;

  /** 路由页面路径 */
  static readonly PAGE_INDEX: string = 'pages/Index';
  static readonly PAGE_CHECK_IN: string = 'pages/MoodCheckIn';
  static readonly PAGE_HISTORY: string = 'pages/MoodHistory';
  static readonly PAGE_DETAIL: string = 'pages/MoodDetail';
  static readonly PAGE_SETTINGS: string = 'pages/Settings';
  static readonly PAGE_RELAX_INDEX: string = 'pages/RelaxIndex';
  static readonly PAGE_WHITE_NOISE: string = 'pages/WhiteNoise';
  static readonly PAGE_BREATHING: string = 'pages/Breathing';
  static readonly PAGE_ARTICLE: string = 'pages/ArticleWeb';
}
