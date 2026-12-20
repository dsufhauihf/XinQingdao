/**
 * 首页「心晴岛」
 * 包含：问候语、今日心情卡片（条件渲染：加载中 / 错误 / 已打卡 / 未打卡）、
 *       快捷入口网格（Grid）、每日贴士轮播（Swiper，HTTP 请求 + 离线兜底）、最近记录（MoodCard 复用）
 */
import { router, promptAction } from '@kit.ArkUI';
import { common, Want } from '@kit.AbilityKit';
import { BusinessError, emitter } from '@kit.BasicServicesKit';
import { Theme, DateUtil } from '../common/Theme';
import { Constants } from '../common/Constants';
import { MoodRecord, findMoodOption, stressColor, stressLevelText } from '../model/MoodRecord';
import { TipItem, OFFLINE_TIPS } from '../model/TipData';
import { TipService, TipResult } from '../service/TipService';
import { RdbHelper } from '../service/RdbHelper';
import { PrefHelper } from '../service/PrefHelper';
import { MoodCard } from '../components/MoodCard';
import { EmptyView } from '../components/EmptyView';

interface QuickAction {
  key: string;
  emoji: string;
  title: string;
  sub: string;
  bg: string;
}

const QUICK_ACTIONS: QuickAction[] = [
  { key: 'checkin', emoji: '✍️', title: '情绪打卡', sub: '30 秒记录此刻', bg: '#FFF3DC' },
  { key: 'history', emoji: '📖', title: '心情日记', sub: '回看与统计', bg: '#E3F5F1' },
  { key: 'relax', emoji: '🌊', title: '放松空间', sub: '白噪音 · 呼吸', bg: '#E4EFFA' },
  { key: 'settings', emoji: '⚙️', title: '偏好设置', sub: '昵称与提醒', bg: '#EFEFFA' }
];

@Entry
@Component
struct Index {
  @State nickname: string = '岛民小伙伴';
  @State pageLoading: boolean = true;
  @State loadError: string = '';
  @State hasToday: boolean = false;
  @State todayId: number = 0;
  @State todayEmoji: string = '';
  @State todayMood: string = '';
  @State todayStress: number = 5;
  @State todayDiary: string = '';
  @State todayTags: string = '';
  @State todayTime: number = 0;
  @State recentList: MoodRecord[] = [];
  @State totalCount: number = 0;
  @State dailyTip: boolean = true;
  @State tips: TipItem[] = [];
  /** 贴士加载状态：loading | ok | empty | error（请求失败，展示离线兜底） */
  @State tipState: string = 'loading';
  @State tipErrorMsg: string = '';
  @State breathBanner: boolean = false;
  private lastResultKey: string = '';

  /** Emitter 回调：主 Ability 内情绪打卡保存成功 -> 刷新首页 */
  private onMoodSaved: (data: emitter.EventData) => void = (data: emitter.EventData) => {
    this.loadHomeData();
  };
  /** Emitter 回调：来自 RelaxAbility 的呼吸训练完成通知 */
  private onBreathDone: (data: emitter.EventData) => void = (data: emitter.EventData) => {
    this.breathBanner = true;
  };
  /** Emitter 回调：记录被修改或删除 -> 刷新首页 */
  private onRecordChanged: (data: emitter.EventData) => void = (data: emitter.EventData) => {
    this.loadHomeData();
  };

  aboutToAppear(): void {
    // 订阅跨页面 / 跨 Ability 的公共事件
    emitter.on({ eventId: Constants.EVENT_MOOD_SAVED }, this.onMoodSaved);
    emitter.on({ eventId: Constants.EVENT_BREATH_DONE }, this.onBreathDone);
    emitter.on({ eventId: Constants.EVENT_RECORD_CHANGED }, this.onRecordChanged);
    this.loadTips();
  }

  onPageShow(): void {
    // 首次进入以及从子页面返回时都会触发：处理返回参数 + 重新读取设置和记录
    this.handleBackResult();
    this.loadSettingsAndData();
  }

  aboutToDisappear(): void {
    // 取消订阅，防止内存泄漏
    emitter.off(Constants.EVENT_MOOD_SAVED, this.onMoodSaved);
    emitter.off(Constants.EVENT_BREATH_DONE, this.onBreathDone);
    emitter.off(Constants.EVENT_RECORD_CHANGED, this.onRecordChanged);
  }

  /** 读取偏好设置并加载首页数据 */
  private async loadSettingsAndData(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    try {
      await PrefHelper.init(context);
      const settings = await PrefHelper.load();
      this.nickname = settings.nickname;
      this.dailyTip = settings.dailyTip;
      await RdbHelper.init(context);
      await this.loadHomeData();
    } catch (err) {
      const e = err as BusinessError;
      this.pageLoading = false;
      this.loadError = '数据加载失败：' + (e.message !== undefined ? e.message : '未知错误');
    }
  }

  /** 从数据库读取今日最新记录与最近记录 */
  private async loadHomeData(): Promise<void> {
    try {
      const list: MoodRecord[] = await RdbHelper.queryAll();
      this.totalCount = list.length;
      this.loadError = '';
      if (list.length > 0) {
        const latest = list[0];
        this.hasToday = DateUtil.isSameDay(latest.createdAt, new Date().getTime());
        this.todayId = latest.id;
        this.todayEmoji = latest.emoji;
        this.todayMood = latest.mood;
        this.todayStress = latest.stress;
        this.todayDiary = latest.diary;
        this.todayTags = latest.tags;
        this.todayTime = latest.createdAt;
        this.recentList = list.slice(0, 3);
      } else {
        this.hasToday = false;
        this.todayId = 0;
        this.recentList = [];
      }
      this.pageLoading = false;
    } catch (err) {
      const e = err as BusinessError;
      this.pageLoading = false;
      this.loadError = '读取心情记录失败：' + (e.message !== undefined ? e.message : '未知错误');
    }
  }

  /** 请求 Mock 接口获取每日贴士；失败则切换离线兜底数据并提示错误 */
  private async loadTips(): Promise<void> {
    this.tipState = 'loading';
    const result: TipResult = await TipService.fetchTips();
    if (result.ok) {
      this.tips = result.tips;
      this.tipErrorMsg = '';
      this.tipState = result.empty ? 'empty' : 'ok';
    } else {
      this.tips = OFFLINE_TIPS.slice();
      this.tipErrorMsg = result.message;
      this.tipState = 'error';
    }
  }

  /** 处理详情页 router.back 带回的结果参数 */
  private handleBackResult(): void {
    const raw = router.getParams();
    if (!raw) {
      return;
    }
    const p = raw as Record<string, Object>;
    const key = p['resultKey'] as string;
    const msg = p['resultMsg'] as string;
    if (key && msg && key !== this.lastResultKey) {
      this.lastResultKey = key;
      promptAction.showToast({ message: msg });
    }
  }

  private goCheckIn(): void {
    router.pushUrl({ url: Constants.PAGE_CHECK_IN });
  }

  private goHistory(): void {
    router.pushUrl({ url: Constants.PAGE_HISTORY });
  }

  private goSettings(): void {
    router.pushUrl({ url: Constants.PAGE_SETTINGS });
  }

  private goDetail(id: number): void {
    router.pushUrl({
      url: Constants.PAGE_DETAIL,
      params: { 'id': id, 'from': Constants.PAGE_INDEX }
    });
  }

  /** 启动第二个 UIAbility「放松空间」，通过 Want.parameters 传递当前心情 */
  private startRelax(): void {
    const mood: string = this.hasToday ? this.todayMood : '平静';
    const context = getContext(this) as common.UIAbilityContext;
    const want: Want = {
      bundleName: Constants.BUNDLE_NAME,
      abilityName: Constants.RELAX_ABILITY,
      parameters: { 'mood': mood, 'from': Constants.PAGE_INDEX }
    };
    context.startAbility(want).catch((err: BusinessError) => {
      promptAction.showToast({
        message: '打开放松空间失败：' + (err.message !== undefined ? err.message : '未知错误')
      });
    });
  }

  private handleQuick(key: string): void {
    if (key === 'checkin') {
      this.goCheckIn();
    } else if (key === 'history') {
      this.goHistory();
    } else if (key === 'relax') {
      this.startRelax();
    } else {
      this.goSettings();
    }
  }

  /** 贴士卡片内容（被 Swiper 循环渲染复用） */
  @Builder
  TipCard(tip: TipItem) {
    Column() {
      Row() {
        Text('#' + tip.tag)
          .fontSize(11)
          .fontColor(Theme.PRIMARY)
          .backgroundColor(Theme.MINT_LIGHT)
          .borderRadius(9)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        Text('适合心情：' + tip.mood)
          .fontSize(11)
          .fontColor(Theme.TEXT_LIGHT)
          .margin({ left: 8 })
      }

      Text(tip.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.TEXT_MAIN)
        .margin({ top: 8 })
      Text(tip.content)
        .fontSize(12)
        .fontColor(Theme.TEXT_SUB)
        .lineHeight(18)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 6 })
    }
    .width('100%')
    .height(150)
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .backgroundColor(Theme.CARD_BG)
    .borderRadius(18)
  }

  build() {
    Stack() {
      // 背景渐变：雾蓝 -> 薄荷白 -> 暖奶白
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[Theme.BG_TOP, 0.0], [Theme.BG_MID, 0.45], [Theme.BG_BOTTOM, 1.0]]
        })

      Scroll() {
        Column() {
          // ---------- 顶部问候 ----------
          Row() {
            Column() {
              Text(DateUtil.greeting() + '，' + this.nickname)
                .fontSize(23)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.TEXT_MAIN)
              Text(DateUtil.formatMonthDay(new Date().getTime()) + ' 周' + DateUtil.weekdayLabel(new Date().getTime()) +
                ' · 已记录 ' + this.totalCount + ' 次心情')
                .fontSize(12)
                .fontColor(Theme.TEXT_SUB)
                .margin({ top: 6 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('⚙️')
              .fontSize(20)
              .width(42)
              .height(42)
              .textAlign(TextAlign.Center)
              .backgroundColor(Theme.CARD_BG)
              .borderRadius(21)
              .onClick(() => {
                this.goSettings();
              })
          }
          .width('100%')
          .margin({ top: 14 })

          // ---------- 呼吸训练完成提示（跨 Ability 事件驱动） ----------
          if (this.breathBanner) {
            Row() {
              Text('🌬️')
                .fontSize(20)
              Text('你刚刚完成了一次呼吸训练，来记录一下此刻的心情吧')
                .fontSize(12)
                .fontColor(Theme.PRIMARY_DEEP)
                .layoutWeight(1)
                .margin({ left: 8 })
              Text('去打卡')
                .fontSize(12)
                .fontColor('#FFFFFF')
                .backgroundColor(Theme.PRIMARY)
                .borderRadius(12)
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                .onClick(() => {
                  this.breathBanner = false;
                  this.goCheckIn();
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Theme.MINT_LIGHT)
            .borderRadius(16)
            .margin({ top: 14 })
          }

          // ---------- 今日心情卡片（条件渲染 4 种状态） ----------
          if (this.pageLoading) {
            Column() {
              LoadingProgress()
                .width(36)
                .height(36)
                .color(Theme.PRIMARY)
              Text('正在整理你的心情小屋…')
                .fontSize(13)
                .fontColor(Theme.TEXT_SUB)
                .margin({ top: 10 })
            }
            .width('100%')
            .height(150)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(22)
            .margin({ top: 16 })
          } else if (this.loadError.length > 0) {
            Column() {
              Text('😥')
                .fontSize(40)
              Text(this.loadError)
                .fontSize(13)
                .fontColor(Theme.DANGER)
                .margin({ top: 8 })
                .textAlign(TextAlign.Center)
              Button('重新加载')
                .fontSize(13)
                .height(34)
                .backgroundColor(Theme.PRIMARY)
                .fontColor('#FFFFFF')
                .borderRadius(17)
                .margin({ top: 12 })
                .onClick(() => {
                  this.pageLoading = true;
                  this.loadSettingsAndData();
                })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(22)
            .margin({ top: 16 })
          } else if (this.hasToday) {
            Column() {
              Row() {
                Column() {
                  Text(this.todayEmoji)
                    .fontSize(38)
                }
                .width(72)
                .height(72)
                .borderRadius(36)
                .backgroundColor(findMoodOption(this.todayMood).softColor)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)

                Column() {
                  Text('今日心情 · ' + this.todayMood)
                    .fontSize(12)
                    .fontColor(Theme.TEXT_SUB)
                  Text(findMoodOption(this.todayMood).comfort)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Theme.TEXT_MAIN)
                    .margin({ top: 4 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row() {
                    Text('压力 ' + this.todayStress + '/10 · ' + stressLevelText(this.todayStress))
                      .fontSize(11)
                      .fontColor(stressColor(this.todayStress))
                    Text('  ' + DateUtil.formatTime(this.todayTime) + ' 打卡')
                      .fontSize(11)
                      .fontColor(Theme.TEXT_LIGHT)
                  }
                  .margin({ top: 6 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 14 })
              }
              .width('100%')

              Row() {
                Button('再记一条')
                  .fontSize(13)
                  .height(36)
                  .backgroundColor(Theme.MINT_LIGHT)
                  .fontColor(Theme.PRIMARY_DEEP)
                  .borderRadius(18)
                  .layoutWeight(1)
                  .onClick(() => {
                    this.goCheckIn();
                  })
                Button('查看详情')
                  .fontSize(13)
                  .height(36)
                  .backgroundColor(Theme.PRIMARY)
                  .fontColor('#FFFFFF')
                  .borderRadius(18)
                  .layoutWeight(1)
                  .margin({ left: 10 })
                  .onClick(() => {
                    this.goDetail(this.todayId);
                  })
              }
              .width('100%')
              .margin({ top: 14 })
            }
            .width('100%')
            .padding(18)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(22)
            .margin({ top: 16 })
            .shadow({ radius: 18, color: Theme.SHADOW, offsetX: 0, offsetY: 6 })
          } else {
            Column() {
              EmptyView({
                emoji: '🏝️',
                title: '今天还没有打卡',
                subtitle: '花 30 秒记录此刻的心情，让心晴岛陪你一起看见情绪',
                actionText: '✍️ 记录此刻心情',
                onAction: () => {
                  this.goCheckIn();
                }
              })
            }
            .margin({ top: 16 })
          }

          // ---------- 快捷入口（Grid 网格） ----------
          Text('快捷入口')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .width('100%')
            .margin({ top: 24 })

          Grid() {
            ForEach(QUICK_ACTIONS, (item: QuickAction) => {
              GridItem() {
                Row() {
                  Text(item.emoji)
                    .fontSize(26)
                    .width(46)
                    .height(46)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(23)
                  Column() {
                    Text(item.title)
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(Theme.TEXT_MAIN)
                    Text(item.sub)
                      .fontSize(11)
                      .fontColor(Theme.TEXT_SUB)
                      .margin({ top: 3 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 10 })
                }
                .width('100%')
                .height('100%')
                .padding({ left: 10, right: 6 })
                .backgroundColor(item.bg)
                .borderRadius(18)
                .onClick(() => {
                  this.handleQuick(item.key);
                })
              }
            }, (item: QuickAction) => item.key)
          }
          .columnsTemplate('1fr 1fr')
          .rowsTemplate('1fr 1fr')
          .columnsGap(12)
          .rowsGap(12)
          .width('100%')
          .height(184)
          .margin({ top: 10 })

          // ---------- 今日贴士（Swiper 轮播 + 条件渲染） ----------
          Row() {
            Text('今日贴士')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.TEXT_MAIN)
            Blank()
            if (this.tipState === 'ok') {
              Text('● 来自 Mock 接口')
                .fontSize(11)
                .fontColor(Theme.PRIMARY)
            } else if (this.tipState === 'error') {
              Text('● 离线兜底')
                .fontSize(11)
                .fontColor(Theme.WARM_DEEP)
            } else if (this.tipState === 'loading') {
              Text('加载中…')
                .fontSize(11)
                .fontColor(Theme.TEXT_LIGHT)
            }
          }
          .width('100%')
          .margin({ top: 24 })

          if (!this.dailyTip) {
            Row() {
              Text('💤 每日贴士已在「设置」中关闭')
                .fontSize(13)
                .fontColor(Theme.TEXT_SUB)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(18)
            .margin({ top: 10 })
          } else if (this.tipState === 'loading') {
            Row() {
              LoadingProgress()
                .width(26)
                .height(26)
                .color(Theme.PRIMARY)
              Text('正在获取今日贴士…')
                .fontSize(13)
                .fontColor(Theme.TEXT_SUB)
                .margin({ left: 10 })
            }
            .width('100%')
            .height(96)
            .padding({ left: 16, right: 16 })
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(18)
            .margin({ top: 10 })
          } else if (this.tipState === 'empty') {
            Column() {
              EmptyView({
                emoji: '🌤️',
                title: '今日暂无贴士',
                subtitle: 'Mock 接口返回了空列表，晚点再来看看吧',
                actionText: '重新获取',
                onAction: () => {
                  this.loadTips();
                }
              })
            }
            .margin({ top: 10 })
          } else if (this.tipState === 'error') {
            Column() {
              // 错误提示 + 重试入口
              Row() {
                Text('📡 网络开小差了：' + this.tipErrorMsg)
                  .fontSize(11)
                  .fontColor(Theme.WARM_DEEP)
                  .layoutWeight(1)
                  .maxLines(2)
                Text('重试')
                  .fontSize(12)
                  .fontColor('#FFFFFF')
                  .backgroundColor(Theme.WARM_DEEP)
                  .borderRadius(10)
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .margin({ left: 8 })
                  .onClick(() => {
                    this.loadTips();
                  })
              }
              .width('100%')
              .margin({ bottom: 10 })

              // 离线兜底贴士仍然可读
              Swiper() {
                ForEach(this.tips, (tip: TipItem) => {
                  this.TipCard(tip)
                }, (tip: TipItem) => 'offline_' + tip.id)
              }
              .autoPlay(true)
              .interval(5000)
              .loop(true)
              .indicator(true)
              .height(150)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(18)
            .margin({ top: 10 })
          } else {
            Column() {
              Swiper() {
                ForEach(this.tips, (tip: TipItem) => {
                  this.TipCard(tip)
                }, (tip: TipItem) => 'online_' + tip.id)
              }
              .autoPlay(true)
              .interval(5000)
              .loop(true)
              .indicator(true)
              .height(150)
            }
            .margin({ top: 10 })
          }

          // ---------- 最近记录（复用 MoodCard 自定义组件） ----------
          if (this.recentList.length > 0) {
            Row() {
              Text('最近记录')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.TEXT_MAIN)
              Blank()
              Text('查看全部 ›')
                .fontSize(13)
                .fontColor(Theme.PRIMARY)
                .onClick(() => {
                  this.goHistory();
                })
            }
            .width('100%')
            .margin({ top: 24 })

            Column() {
              ForEach(this.recentList, (rec: MoodRecord) => {
                Column() {
                  MoodCard({
                    emoji: rec.emoji,
                    mood: rec.mood,
                    stress: rec.stress,
                    tags: rec.tags,
                    diary: rec.diary,
                    createdAt: rec.createdAt,
                    onCardClick: () => {
                      this.goDetail(rec.id);
                    }
                  })
                }
                .margin({ bottom: 10 })
              }, (rec: MoodRecord) => 'recent_' + rec.id)
            }
            .width('100%')
            .margin({ top: 10 })
          }

          Text('—— 心晴岛 · 陪你把情绪说给海听 ——')
            .fontSize(11)
            .fontColor(Theme.TEXT_LIGHT)
            .margin({ top: 18, bottom: 30 })
        }
        .width('100%')
        .padding({ left: 18, right: 18 })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }
}
