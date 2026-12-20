/**
 * 占位页：白噪音播放
 * 第 2 批将实现完整功能（音频播放、定时关闭、音量调节）
 */
import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';

@Entry
@Component
struct WhiteNoise {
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
          Text('白噪音')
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
          Text('「白噪音」播放页正在建设中，将在第 2 批完成\n包括雨声、海浪、森林等音频播放与定时关闭')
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
