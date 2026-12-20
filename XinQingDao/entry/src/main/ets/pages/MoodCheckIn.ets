/**
 * 情绪打卡页
 * 交互组件：心情单选、压力 Slider、标签多选（TagSelector + Checkbox）、日记 TextArea、按钮
 * 输入校验：必须选择心情；日记 5-200 字；校验失败给出内联错误 + Toast 反馈
 * 保存成功后：写入关系型数据库 -> Emitter 广播 -> 返回首页
 */
import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { BusinessError, emitter } from '@kit.BasicServicesKit';
import { Theme } from '../common/Theme';
import { Constants } from '../common/Constants';
import { MoodRecord, MOOD_OPTIONS, MoodOption, stressColor, stressLevelText } from '../model/MoodRecord';
import { RdbHelper } from '../service/RdbHelper';
import { TagSelector } from '../components/TagSelector';

const DIARY_MIN_LEN: number = 5;
const DIARY_MAX_LEN: number = 200;

@Entry
@Component
struct MoodCheckIn {
  /** 已选心情标签，空字符串表示尚未选择 */
  @State selectedMood: string = '';
  /** 压力值 1-10 */
  @State stress: number = 5;
  /** 已选情绪标签（通过 @Link 传给 TagSelector） */
  @State selectedTags: string[] = [];
  /** 心情日记 */
  @State diary: string = '';
  /** 校验错误提示 */
  @State errorMsg: string = '';
  @State saving: boolean = false;

  aboutToAppear(): void {
    this.initDb();
  }

  private async initDb(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await RdbHelper.init(context);
    } catch (err) {
      const e = err as BusinessError;
      this.errorMsg = '数据库初始化失败：' + (e.message !== undefined ? e.message : '未知错误');
    }
  }

  /** 校验表单，返回是否通过 */
  private validate(): boolean {
    if (this.selectedMood.length === 0) {
      this.errorMsg = '请先选择一个最接近此刻的心情';
      promptAction.showToast({ message: this.errorMsg, duration: 2000 });
      return false;
    }
    const text: string = this.diary.trim();
    if (text.length < DIARY_MIN_LEN) {
      this.errorMsg = '心情日记至少写 ' + DIARY_MIN_LEN + ' 个字，哪怕只是一句“今天有点累”';
      promptAction.showToast({ message: this.errorMsg, duration: 2000 });
      return false;
    }
    if (text.length > DIARY_MAX_LEN) {
      this.errorMsg = '心情日记最多 ' + DIARY_MAX_LEN + ' 个字';
      promptAction.showToast({ message: this.errorMsg, duration: 2000 });
      return false;
    }
    this.errorMsg = '';
    return true;
  }

  /** 保存记录：校验 -> 写库 -> Emitter 广播 -> 返回 */
  private async saveRecord(): Promise<void> {
    if (this.saving) {
      return;
    }
    if (!this.validate()) {
      return;
    }
    this.saving = true;
    try {
      const option: MoodOption = this.getSelectedOption();
      const record = new MoodRecord();
      record.mood = option.label;
      record.emoji = option.emoji;
      record.stress = this.stress;
      record.tags = this.selectedTags.join('、');
      record.diary = this.diary.trim();
      record.createdAt = new Date().getTime();

      await RdbHelper.add(record);
      // 通知首页 / 放松空间：有新的心情产生
      const eventData: emitter.EventData = {
        data: { 'mood': record.mood, 'stress': record.stress }
      };
      emitter.emit({ eventId: Constants.EVENT_MOOD_SAVED }, eventData);
      promptAction.showToast({ message: '已保存～愿好心情留在岛上', duration: 2000 });
      router.back();
    } catch (err) {
      const e = err as BusinessError;
      this.errorMsg = '保存失败：' + (e.message !== undefined ? e.message : '未知错误');
      promptAction.showToast({ message: this.errorMsg, duration: 2000 });
    }
    this.saving = false;
  }

  private getSelectedOption(): MoodOption {
    for (let i = 0; i < MOOD_OPTIONS.length; i++) {
      if (MOOD_OPTIONS[i].label === this.selectedMood) {
        return MOOD_OPTIONS[i];
      }
    }
    return MOOD_OPTIONS[1];
  }

  private clearError(): void {
    if (this.errorMsg.length > 0) {
      this.errorMsg = '';
    }
  }

  @Builder
  SectionTitle(title: string, required: boolean) {
    Row() {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.TEXT_MAIN)
      if (required) {
        Text(' *')
          .fontSize(16)
          .fontColor(Theme.DANGER)
      }
    }
    .width('100%')
    .margin({ top: 20, bottom: 10 })
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[Theme.BG_TOP, 0.0], [Theme.BG_MID, 0.4], [Theme.BG_BOTTOM, 1.0]]
        })

      Column() {
        // ---------- 顶部导航 ----------
        Row() {
          Text('‹')
            .fontSize(30)
            .fontColor(Theme.TEXT_MAIN)
            .width(40)
            .height(40)
            .textAlign(TextAlign.Center)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(20)
            .onClick(() => {
              router.back();
            })
          Text('情绪打卡')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ left: 12 })
          Blank()
          Text('30 秒 · 记录此刻')
            .fontSize(12)
            .fontColor(Theme.TEXT_SUB)
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 12, bottom: 6 })

        Scroll() {
          Column() {
            // ---------- 1. 心情单选 ----------
            this.SectionTitle('此刻的心情是？', true)

            Row() {
              ForEach(MOOD_OPTIONS, (item: MoodOption) => {
                Column() {
                  Column() {
                    Text(item.emoji)
                      .fontSize(28)
                  }
                  .width(50)
                  .height(50)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(item.softColor)
                  .borderRadius(25)
                  .border({
                    width: this.selectedMood === item.label ? 2.5 : 0,
                    color: item.color
                  })
                  Text(item.label)
                    .fontSize(12)
                    .fontColor(this.selectedMood === item.label ? Theme.TEXT_MAIN : Theme.TEXT_SUB)
                    .fontWeight(this.selectedMood === item.label ? FontWeight.Bold : FontWeight.Normal)
                    .margin({ top: 6 })
                }
                .layoutWeight(1)
                .onClick(() => {
                  this.selectedMood = item.label;
                  this.clearError();
                })
              }, (item: MoodOption) => item.label)
            }
            .width('100%')
            .padding({ top: 14, bottom: 14, left: 6, right: 6 })
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(20)

            if (this.selectedMood.length > 0) {
              Row() {
                Text('💬')
                  .fontSize(14)
                Text(this.getSelectedOption().comfort)
                  .fontSize(13)
                  .fontColor(Theme.TEXT_MAIN)
                  .layoutWeight(1)
                  .margin({ left: 6 })
                  .lineHeight(19)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.getSelectedOption().softColor)
              .borderRadius(14)
              .margin({ top: 10 })
            }

            // ---------- 2. 压力滑块 ----------
            this.SectionTitle('现在的压力有多大？', false)

            Column() {
              Row() {
                Text('压力值')
                  .fontSize(13)
                  .fontColor(Theme.TEXT_SUB)
                Text(this.stress.toString())
                  .fontSize(30)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(stressColor(this.stress))
                  .margin({ left: 8 })
                Text('/ 10 · ' + stressLevelText(this.stress))
                  .fontSize(13)
                  .fontColor(stressColor(this.stress))
                  .margin({ left: 4, bottom: 4 })
                Blank()
                Text(this.pressureEmoji())
                  .fontSize(28)
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)

              Slider({
                value: this.stress,
                min: 1,
                max: 10,
                step: 1,
                style: SliderStyle.OutSet
              })
                .width('100%')
                .blockColor('#FFFFFF')
                .trackColor(Theme.LINE)
                .selectedColor(stressColor(this.stress))
                .trackThickness(8)
                .margin({ top: 8 })
                .onChange((value: number, mode: SliderChangeMode) => {
                  this.stress = Math.round(value);
                })

              Row() {
                Text('1 · 很轻松')
                  .fontSize(11)
                  .fontColor(Theme.TEXT_LIGHT)
                Blank()
                Text('10 · 快喘不过气')
                  .fontSize(11)
                  .fontColor(Theme.TEXT_LIGHT)
              }
              .width('100%')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 12 })
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(20)

            // ---------- 3. 情绪标签多选 ----------
            this.SectionTitle('是什么带来的感受？（可多选）', false)

            Column() {
              TagSelector({ selected: $selectedTags })
              Text(this.selectedTags.length > 0 ? '已选 ' + this.selectedTags.length + ' 个：' + this.selectedTags.join('、') : '没有合适的也可以不选')
                .fontSize(12)
                .fontColor(Theme.TEXT_LIGHT)
                .width('100%')
                .margin({ top: 2 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(20)

            // ---------- 4. 心情日记 ----------
            this.SectionTitle('写一句此刻的感受', true)

            Column() {
              TextArea({
                text: this.diary,
                placeholder: '例如：今天复习到很晚，有点担心考不好……（至少 5 个字）'
              })
                .maxLength(DIARY_MAX_LEN)
                .width('100%')
                .height(120)
                .fontSize(14)
                .fontColor(Theme.TEXT_MAIN)
                .placeholderColor(Theme.TEXT_LIGHT)
                .backgroundColor(Theme.MASK)
                .borderRadius(14)
                .padding(12)
                .border({
                  width: this.errorMsg.length > 0 ? 1.5 : 0,
                  color: Theme.DANGER
                })
                .onChange((value: string) => {
                  this.diary = value;
                  this.clearError();
                })

              Row() {
                Text('至少 ' + DIARY_MIN_LEN + ' 个字，最多 ' + DIARY_MAX_LEN + ' 个字')
                  .fontSize(11)
                  .fontColor(Theme.TEXT_LIGHT)
                Blank()
                Text(this.diary.length + ' / ' + DIARY_MAX_LEN)
                  .fontSize(11)
                  .fontColor(this.diary.length >= DIARY_MIN_LEN ? Theme.PRIMARY : Theme.WARM_DEEP)
              }
              .width('100%')
              .margin({ top: 8 })
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Theme.CARD_BG)
            .borderRadius(20)

            // ---------- 校验错误提示 ----------
            if (this.errorMsg.length > 0) {
              Row() {
                Text('⚠️')
                  .fontSize(14)
                Text(this.errorMsg)
                  .fontSize(13)
                  .fontColor(Theme.DANGER)
                  .layoutWeight(1)
                  .margin({ left: 6 })
                  .lineHeight(18)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FDEDE6')
              .borderRadius(14)
              .margin({ top: 12 })
            }

            // ---------- 操作按钮 ----------
            Button(this.saving ? '保存中…' : '🌊 保存这次打卡')
              .width('100%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor(Theme.PRIMARY)
              .borderRadius(24)
              .enabled(!this.saving)
              .margin({ top: 20 })
              .onClick(() => {
                this.saveRecord();
              })

            Button('取消，返回首页')
              .width('100%')
              .height(44)
              .fontSize(14)
              .fontColor(Theme.TEXT_SUB)
              .backgroundColor(Color.Transparent)
              .margin({ top: 6, bottom: 30 })
              .onClick(() => {
                router.back();
              })
          }
          .width('100%')
          .padding({ left: 18, right: 18 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  private pressureEmoji(): string {
    if (this.stress <= 3) {
      return '🍃';
    } else if (this.stress <= 6) {
      return '🌤️';
    } else if (this.stress <= 8) {
      return '🌧️';
    }
    return '⛈️';
  }
}
