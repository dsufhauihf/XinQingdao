/**
 * 情绪心情数据模型与静态字典
 */

/** 一条心情打卡记录（与关系型数据库表 mood_record 对应） */
export class MoodRecord {
  id: number = 0;
  /** 心情标签：开心 / 平静 / 一般 / 焦虑 / 难过 */
  mood: string = '';
  /** 心情表情 */
  emoji: string = '';
  /** 压力值 1-10 */
  stress: number = 5;
  /** 情绪标签，使用顿号连接，如「学业、睡眠」 */
  tags: string = '';
  /** 心情日记 */
  diary: string = '';
  /** 创建时间（毫秒时间戳） */
  createdAt: number = 0;
}

/** 心情选项 */
export interface MoodOption {
  label: string;
  emoji: string;
  color: string;
  softColor: string;
  /** 推荐的白噪音 id */
  noiseId: string;
  /** 一句共情文案 */
  comfort: string;
}

export const MOOD_OPTIONS: MoodOption[] = [
  {
    label: '开心', emoji: '😄', color: '#FFC96B', softColor: '#FFF3DC', noiseId: 'forest',
    comfort: '真好，把这份开心好好收藏起来吧！'
  },
  {
    label: '平静', emoji: '😌', color: '#7FC8C0', softColor: '#E3F5F1', noiseId: 'ocean',
    comfort: '平静是很珍贵的状态，保持这份从容。'
  },
  {
    label: '一般', emoji: '😐', color: '#A9BBD4', softColor: '#EDF2F8', noiseId: 'white',
    comfort: '平平淡淡也没关系，给自己一点小休息。'
  },
  {
    label: '焦虑', emoji: '😰', color: '#F3A58C', softColor: '#FDEDE6', noiseId: 'rain',
    comfort: '焦虑说明你在乎，先慢下来，跟我做几次深呼吸。'
  },
  {
    label: '难过', emoji: '😢', color: '#A6A6E0', softColor: '#EFEFFA', noiseId: 'ocean',
    comfort: '难过的时候不用硬撑，允许自己休息一会儿。'
  }
];

/** 情绪标签（可多选） */
export const MOOD_TAGS: string[] = ['学业', '考试', '人际', '睡眠', '家庭', '未来', '身体', '其他'];

/** 历史页筛选项 */
export const MOOD_FILTERS: string[] = ['全部', '开心', '平静', '一般', '焦虑', '难过'];

/** 根据心情标签取选项 */
export function findMoodOption(label: string): MoodOption {
  for (let i = 0; i < MOOD_OPTIONS.length; i++) {
    if (MOOD_OPTIONS[i].label === label) {
      return MOOD_OPTIONS[i];
    }
  }
  return MOOD_OPTIONS[1];
}

/** 根据压力值给出文字描述 */
export function stressLevelText(stress: number): string {
  if (stress <= 2) {
    return '很轻松';
  } else if (stress <= 4) {
    return '还不错';
  } else if (stress <= 6) {
    return '有些压力';
  } else if (stress <= 8) {
    return '压力较大';
  }
  return '快喘不过气啦';
}

/** 根据压力值给出颜色 */
export function stressColor(stress: number): string {
  if (stress <= 4) {
    return '#7FC8C0';
  } else if (stress <= 6) {
    return '#FFC96B';
  } else if (stress <= 8) {
    return '#F5A65B';
  }
  return '#E57373';
}
