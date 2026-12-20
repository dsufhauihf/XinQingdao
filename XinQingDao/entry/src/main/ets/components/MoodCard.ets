/**
 * 自定义组件：一条心情记录卡片
 * 复用于：心情日记历史列表（MoodHistory）、首页「最近记录」（Index）
 */
import { Theme, DateUtil } from '../common/Theme';
import { findMoodOption, stressColor, stressLevelText } from '../model/MoodRecord';

@Component
export struct MoodCard {
  emoji: string = '😌';
  mood: string = '平静';
  stress: number = 5;
  tags: string = '';
  diary: string = '';
  createdAt: number = 0;
  /** 是否显示右上角时间（小尺寸场景可关闭） */
  showTime: boolean = true;
  /** 点击卡片回调 */
  onCardClick: () => void = () => {
  };
  /** 长按卡片回调 */
  onCardLongPress: () => void = () => {
  };

  build() {
    Row() {
      // 左侧：心情表情
      Column() {
        Text(this.emoji)
          .fontSize(28)
      }
      .width(54)
      .height(54)
      .borderRadius(27)
      .backgroundColor(findMoodOption(this.mood).softColor)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 右侧：内容
      Column() {
        Row() {
          Text(this.mood)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
          Text('压力 ' + this.stress + '/10 · ' + stressLevelText(this.stress))
            .fontSize(11)
            .fontColor(stressColor(this.stress))
            .backgroundColor(findMoodOption(this.mood).softColor)
            .borderRadius(10)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .margin({ left: 8 })
          Blank()
          if (this.showTime) {
            Text(DateUtil.formatMonthDay(this.createdAt) + ' ' + DateUtil.formatTime(this.createdAt))
              .fontSize(11)
              .fontColor(Theme.TEXT_LIGHT)
          }
        }
        .width('100%')

        if (this.tags.length > 0) {
          Text('#' + this.tags.split('、').join('  #'))
            .fontSize(11)
            .fontColor(Theme.PRIMARY)
            .margin({ top: 6 })
        }

        Text(this.diary)
          .fontSize(13)
          .fontColor(Theme.TEXT_SUB)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(19)
          .margin({ top: 5 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Theme.CARD_BG)
    .borderRadius(18)
    .onClick(() => {
      this.onCardClick();
    })
    .gesture(
      LongPressGesture({ repeat: false })
        .onAction(() => {
          this.onCardLongPress();
        })
    )
  }
}
