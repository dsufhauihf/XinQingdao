/**
 * 自定义组件：情绪标签多选器
 * 使用 @Link 与父组件（MoodCheckIn）双向同步已选标签数组
 */
import { Theme } from '../common/Theme';
import { MOOD_TAGS } from '../model/MoodRecord';

@Component
export struct TagSelector {
  /** 与父页面 @State selectedTags 双向绑定 */
  @Link selected: string[];
  private tags: string[] = MOOD_TAGS;

  private toggle(tag: string, checked: boolean): void {
    if (checked) {
      if (this.selected.indexOf(tag) < 0) {
        // 重新赋值新数组，确保父组件 @State 能感知变化并刷新界面
        this.selected = this.selected.concat([tag]);
      }
    } else {
      this.selected = this.selected.filter((item: string) => item !== tag);
    }
  }

  build() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.tags, (tag: string) => {
        Row() {
          Checkbox({ name: tag, group: 'moodTagGroup' })
            .select(this.selected.indexOf(tag) >= 0)
            .selectedColor(Theme.PRIMARY)
            .width(18)
            .height(18)
            .onChange((value: boolean) => {
              this.toggle(tag, value);
            })
          Text(tag)
            .fontSize(13)
            .fontColor(this.selected.indexOf(tag) >= 0 ? Theme.PRIMARY_DEEP : Theme.TEXT_SUB)
            .margin({ left: 3 })
            .padding({ top: 4, bottom: 4, right: 4 })
            .onClick(() => {
              this.toggle(tag, this.selected.indexOf(tag) < 0);
            })
        }
        .padding({ left: 4, right: 10, top: 5, bottom: 5 })
        .backgroundColor(this.selected.indexOf(tag) >= 0 ? Theme.MINT_LIGHT : Theme.CARD_BG)
        .borderRadius(15)
        .margin({ right: 8, bottom: 8 })
      }, (tag: string) => tag)
    }
    .width('100%')
  }
}
