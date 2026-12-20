/**
 * 占位页：心情日记（历史记录 + 情绪统计）
 * 第 2 批将实现完整功能（列表、筛选、统计图表、Worker 计算等）
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';

@Entry
@Component
struct MoodHistory {
  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[Theme.BG_TOP, 0.0], [Theme.BG_MID, 0.45], [Theme.BG_BOTTOM, 1.0]]
        })

      Column() {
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
          Text('心情日记')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ left: 12 })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 12, bottom: 6 })

        Column() {
          Text('🚧')
            .fontSize(52)
          Text('待完善')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ top: 12 })
          Text('「心情日记」页面正在建设中，将在第 2 批完成\n包括历史记录列表、心情筛选与情绪统计')
            .fontSize(13)
            .fontColor(Theme.TEXT_SUB)
            .textAlign(TextAlign.Center)
            .lineHeight(20)
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
