/**
 * 每日贴士数据模型 + 离线兜底数据
 */

export interface TipItem {
  id: number;
  title: string;
  content: string;
  tag: string;
  mood: string;
}

/** Mock 接口返回结构 */
export interface TipResponse {
  code: number;
  date: string;
  tips: TipItem[];
}

/** 离线兜底贴士：Mock 服务不可用时使用 */
export const OFFLINE_TIPS: TipItem[] = [
  {
    id: 901, title: '给 worry 设个“专属时间”', tag: '学业减压', mood: '焦虑',
    content: '每天给自己留 15 分钟“担心时间”，把焦虑的事写下来；其他时间冒出来的担心，就告诉自己“留到那时候再想”。'
  },
  {
    id: 902, title: '今天也辛苦了', tag: '自我关怀', mood: '难过',
    content: '情绪没有好坏，难过只是在提醒你：有些需要还没被照顾到。试着对自己说一句“我现在很难过，这没关系”。'
  },
  {
    id: 903, title: '三分钟呼吸空间', tag: '放松技巧', mood: '一般',
    content: '停下手里的事，闭眼做三次缓慢的深呼吸，把注意力放到脚底与地面的接触感上，然后继续手头的事。'
  },
  {
    id: 904, title: '把开心存进“银行”', tag: '积极情绪', mood: '开心',
    content: '记录下今天让你嘴角上扬的一件小事，哪怕只是一杯好喝的奶茶，以后翻出来看会很有力量。'
  }
];
