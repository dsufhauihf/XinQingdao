/**
 * 占位页：4-7-8 呼吸训练
 * 第 2 批将实现完整功能（呼吸动画、阶段计时、轮数设置、完成通知）
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';

@Entry
@Component
struct Breathing {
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
          Text('呼吸训练')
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
          Text('「呼吸训练」页面正在建设中，将在第 2 批完成\n包括 4-7-8 呼吸动画、阶段计时与完成提示')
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
