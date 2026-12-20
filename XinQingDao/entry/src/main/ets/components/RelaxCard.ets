/**
 * 自定义组件：放松项目卡片（白噪音 / 呼吸训练等入口）
 * 复用于：放松空间的白噪音网格（RelaxIndex）
 */
import { Theme } from '../common/Theme';

@Component
export struct RelaxCard {
  emoji: string = '🌊';
  name: string = '';
  desc: string = '';
  color: string = Theme.PRIMARY;
  softColor: string = Theme.MINT_LIGHT;
  /** 右上角小角标，如「推荐」 */
  badge: string = '';
  onCardClick: () => void = () => {
  };

  build() {
    Column() {
      Row() {
        Text(this.emoji)
          .fontSize(34)
        Blank()
        if (this.badge.length > 0) {
          Text(this.badge)
            .fontSize(10)
            .fontColor('#FFFFFF')
            .backgroundColor(this.color)
            .borderRadius(8)
            .padding({ left: 7, right: 7, top: 2, bottom: 2 })
        }
      }
      .width('100%')

      Text(this.name)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.TEXT_MAIN)
        .margin({ top: 8 })
      Text(this.desc)
        .fontSize(11)
        .fontColor(Theme.TEXT_SUB)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(16)
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .width('100%')
    .height(150)
    .backgroundColor(this.softColor)
    .borderRadius(20)
    .onClick(() => {
      this.onCardClick();
    })
  }
}
