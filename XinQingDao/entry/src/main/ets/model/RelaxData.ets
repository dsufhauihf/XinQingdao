/**
 * 放松空间静态数据：白噪音、呼吸训练阶段、心理知识文章
 */

/** 白噪音条目 */
export interface NoiseItem {
  id: string;
  name: string;
  emoji: string;
  desc: string;
  /** rawfile/audio 下的文件名 */
  file: string;
  /** 卡片主色 */
  color: string;
  /** 卡片浅色背景 */
  softColor: string;
  /** 适合的心情 */
  moods: string[];
  /** 推荐语 */
  tip: string;
}

export const NOISE_LIST: NoiseItem[] = [
  {
    id: 'rain', name: '淅沥雨声', emoji: '🌧️',
    desc: '细密温柔的雨点，适合睡前与焦虑时聆听',
    file: 'audio/rain.wav', color: '#6FA8DC', softColor: '#E4EFFA',
    moods: ['焦虑'],
    tip: '把注意力放在雨滴上，让念头像雨水一样自然滑落。'
  },
  {
    id: 'ocean', name: '海浪轻拍', emoji: '🌊',
    desc: '缓慢起伏的海浪，0.1Hz 节律助你放松呼吸',
    file: 'audio/ocean.wav', color: '#4FAEB8', softColor: '#E0F2F3',
    moods: ['平静', '难过'],
    tip: '想象自己正坐在黄昏的沙滩上，海浪一来一回，什么都不用想。'
  },
  {
    id: 'forest', name: '森林清晨', emoji: '🌲',
    desc: '微风穿过树叶，偶尔传来几声鸟鸣',
    file: 'audio/forest.wav', color: '#7BBF8A', softColor: '#E6F4E8',
    moods: ['开心'],
    tip: '带着好奇心听一听：风声、叶声、鸟鸣，此刻你在森林里。'
  },
  {
    id: 'white', name: '柔和白噪音', emoji: '☁️',
    desc: '均匀的白噪音，帮助屏蔽环境干扰、专注学习',
    file: 'audio/white.wav', color: '#9BA8C4', softColor: '#ECEFF6',
    moods: ['一般'],
    tip: '调到一个舒适的音量，让白噪音替你挡住外界的嘈杂。'
  }
];

/** 呼吸训练阶段 */
export interface BreathPhase {
  name: string;
  emoji: string;
  seconds: number;
  targetScale: number;
  color: string;
  tip: string;
}

export const BREATH_PHASES: BreathPhase[] = [
  { name: '吸气', emoji: '🌬️', seconds: 4, targetScale: 1.0, color: '#8FD3C8', tip: '用鼻子缓缓吸气，感受肚子慢慢鼓起来' },
  { name: '屏息', emoji: '⏸️', seconds: 7, targetScale: 1.0, color: '#FFD9A0', tip: '轻轻屏住呼吸，全身放松，不要用力' },
  { name: '呼气', emoji: '😮‍💨', seconds: 8, targetScale: 0.6, color: '#A9C7E8', tip: '用嘴巴慢慢呼气，把压力一起呼出去' }
];

/** 心理知识文章 */
export interface ArticleItem {
  id: string;
  title: string;
  summary: string;
  emoji: string;
  tag: string;
  minutes: number;
}

export const ARTICLES: ArticleItem[] = [
  {
    id: 'stress', title: '考试周压力大？试试这 4 个小方法', emoji: '📚', tag: '学业减压', minutes: 3,
    summary: '把大任务拆小、给担心设个“专属时间”、身体先放松、允许自己休息。'
  },
  {
    id: 'breath', title: '4-7-8 呼吸法：一分钟让身体慢下来', emoji: '🌬️', tag: '放松技巧', minutes: 2,
    summary: '吸气 4 秒、屏息 7 秒、呼气 8 秒，为什么这个节奏能安抚紧张？'
  },
  {
    id: 'sleep', title: '今晚别再数羊：睡前情绪整理指南', emoji: '🌙', tag: '睡眠', minutes: 3,
    summary: '睡前写下三件小事，把脑子里打转的念头“放到纸上”。'
  },
  {
    id: 'emotion', title: '和情绪做朋友：认识你的“情绪天气”', emoji: '🌈', tag: '情绪认知', minutes: 4,
    summary: '情绪像天气一样会来也会走，记录它，是理解自己的第一步。'
  }
];

/** 根据文章 id 查文章 */
export function findArticle(id: string): ArticleItem {
  for (let i = 0; i < ARTICLES.length; i++) {
    if (ARTICLES[i].id === id) {
      return ARTICLES[i];
    }
  }
  return ARTICLES[0];
}

/** 根据心情推荐白噪音 */
export function recommendNoise(mood: string): NoiseItem {
  for (let i = 0; i < NOISE_LIST.length; i++) {
    if (NOISE_LIST[i].moods.indexOf(mood) >= 0) {
      return NOISE_LIST[i];
    }
  }
  return NOISE_LIST[1];
}

/** 根据心情 id 查白噪音 */
export function findNoise(id: string): NoiseItem {
  for (let i = 0; i < NOISE_LIST.length; i++) {
    if (NOISE_LIST[i].id === id) {
      return NOISE_LIST[i];
    }
  }
  return NOISE_LIST[0];
}

/** 根据心情返回放松空间顶部推荐文案 */
export function relaxGreeting(mood: string): string {
  if (mood === '焦虑') {
    return '感受到你有些焦虑，先听一段雨声，跟着呼吸慢下来。';
  } else if (mood === '难过') {
    return '难过的时候不用硬撑，让海浪陪你安静地待一会儿。';
  } else if (mood === '开心') {
    return '心情不错呀！去森林里听一场清晨音乐会吧。';
  } else if (mood === '一般') {
    return '平平淡淡也很好，用柔和的白噪音给大脑放个假。';
  }
  return '此刻的你很平静，去海边听一听海浪的节拍吧。';
}
