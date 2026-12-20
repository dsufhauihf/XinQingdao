/**
 * 占位页：放松空间首页（独立 UIAbility RelaxAbility 的入口页）
 * 第 2 批将实现完整功能（白噪音、呼吸训练、心理知识）
 */
import { common } from '@kit.AbilityKit';
import { Theme } from '../common/Theme';

@Entry
@Component
struct RelaxIndex {
  /** 由 RelaxAbility 通过 AppStorage 写入的当前心情 */
  @StorageProp('relaxMood') relaxMood: string = '平静';

  private closeRelax(): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.terminateSelf();
  }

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
          Text('🌊')
            .fontSize(22)
          Text('放松空间')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ left: 8 })
          Blank()
          Text('当前心情：' + this.relaxMood)
            .fontSize(12)
            .fontColor(Theme.TEXT_SUB)
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 16, bottom: 6 })

        Column() {
          Text('🚧')
            .fontSize(52)
          Text('待完善')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.TEXT_MAIN)
            .margin({ top: 12 })
          Text('「放松空间」正在建设中，将在第 2 批完成\n包括白噪音、4-7-8 呼吸训练与心理知识文章')
            .fontSize(13)
            .fontColor(Theme.TEXT_SUB)
            .textAlign(TextAlign.Center)
            .lineHeight(20)
            .margin({ top: 8 })
          Button('返回心晴岛')
            .fontSize(14)
            .height(40)
            .fontColor('#FFFFFF')
            .backgroundColor(Theme.PRIMARY)
            .borderRadius(20)
            .padding({ left: 24, right: 24 })
            .margin({ top: 20 })
            .onClick(() => {
              this.closeRelax();
            })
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
