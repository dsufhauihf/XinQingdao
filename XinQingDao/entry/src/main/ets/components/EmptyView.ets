/**
 * 自定义组件：空状态 / 提示卡片
 * 复用于：首页（今日未打卡）、历史页（暂无记录）、首页贴士（暂无贴士）
 */
import { Theme } from '../common/Theme';

@Component
export struct EmptyView {
  emoji: string = '🌤️';
  title: string = '暂无内容';
  subtitle: string = '';
  actionText: string = '';
  onAction: () => void = () => {
  };

  build() {
    Column() {
      Text(this.emoji)
        .fontSize(44)
      Text(this.title)
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.TEXT_MAIN)
        .margin({ top: 10 })
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(13)
          .fontColor(Theme.TEXT_SUB)
          .margin({ top: 6 })
          .textAlign(TextAlign.Center)
          .lineHeight(19)
      }
      if (this.actionText.length > 0) {
        Button(this.actionText)
          .fontSize(14)
          .height(38)
          .backgroundColor(Theme.PRIMARY)
          .fontColor('#FFFFFF')
          .borderRadius(19)
          .padding({ left: 24, right: 24 })
          .margin({ top: 14 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 24, bottom: 24, left: 16, right: 16 })
    .backgroundColor(Theme.CARD_BG)
    .borderRadius(20)
  }
}
