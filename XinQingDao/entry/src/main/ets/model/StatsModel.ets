/**
 * 情绪统计模型：Worker 线程与主线程共用
 */
import { MoodRecord, MOOD_OPTIONS } from './MoodRecord';
import { DateUtil } from '../common/Theme';

/** 发送给 Worker 的原始数据 */
export interface StatsInput {
  /** 每条记录的创建时间（毫秒） */
  createdAt: number[];
  /** 每条记录的对应心情 */
  moods: string[];
  /** 每条记录的压力值 */
  stresses: number[];
}

/** 情绪分布项 */
export interface MoodCountItem {
  mood: string;
  emoji: string;
  count: number;
  percent: number;
  color: string;
}

/** 近 7 天压力项 */
export interface WeekStressItem {
  label: string;
  dateText: string;
  value: number;
  hasData: boolean;
}

/** 统计结果 */
export class MoodStats {
  total: number = 0;
  avgStress: string = '0.0';
  /** 连续打卡天数 */
  streakDays: number = 0;
  /** 今日打卡次数 */
  todayCount: number = 0;
  /** 最常出现的情绪 */
  topMood: string = '暂无';
  distribution: MoodCountItem[] = [];
  weekStress: WeekStressItem[] = [];
  /** 一句话总结 */
  summary: string = '还没有记录，去写下第一条心情吧。';
  /** 统计耗时（毫秒），用于证明在 Worker 中完成 */
  costMs: number = 0;
}

/** 空统计（初始占位） */
export function createEmptyStats(): MoodStats {
  const s = new MoodStats();
  for (let i = 0; i < MOOD_OPTIONS.length; i++) {
    s.distribution.push({
      mood: MOOD_OPTIONS[i].label,
      emoji: MOOD_OPTIONS[i].emoji,
      count: 0,
      percent: 0,
      color: MOOD_OPTIONS[i].color
    });
  }
  return s;
}

/** 把数据库记录转换为 Worker 输入 */
export function toStatsInput(list: MoodRecord[]): StatsInput {
  const input: StatsInput = { createdAt: [], moods: [], stresses: [] };
  for (let i = 0; i < list.length; i++) {
    input.createdAt.push(list[i].createdAt);
    input.moods.push(list[i].mood);
    input.stresses.push(list[i].stress);
  }
  return input;
}

/**
 * 核心统计逻辑（纯计算、不依赖 UI）：Worker 线程调用它，
 * 主线程在 Worker 不可用时也用它做兜底。
 */
export function computeStats(input: StatsInput): MoodStats {
  const begin = new Date().getTime();
  const stats = createEmptyStats();
  const n = input.createdAt.length;
  stats.total = n;

  if (n === 0) {
    stats.costMs = new Date().getTime() - begin;
    return stats;
  }

  // 1. 平均压力、压力总和、今日次数、各情绪计数
  let sum = 0;
  let today = 0;
  const now = new Date().getTime();
  const counts: number[] = [];
  for (let i = 0; i < MOOD_OPTIONS.length; i++) {
    counts.push(0);
  }
  for (let i = 0; i < n; i++) {
    sum += input.stresses[i];
    if (DateUtil.isSameDay(input.createdAt[i], now)) {
      today++;
    }
    for (let j = 0; j < MOOD_OPTIONS.length; j++) {
      if (MOOD_OPTIONS[j].label === input.moods[i]) {
        counts[j]++;
        break;
      }
    }
  }
  stats.todayCount = today;
  stats.avgStress = (sum / n).toFixed(1);

  // 2. 情绪分布
  let topIndex = 0;
  for (let j = 0; j < MOOD_OPTIONS.length; j++) {
    stats.distribution[j].count = counts[j];
    stats.distribution[j].percent = Math.round(counts[j] * 100 / n);
    if (counts[j] > counts[topIndex]) {
      topIndex = j;
    }
  }
  stats.topMood = MOOD_OPTIONS[topIndex].emoji + ' ' + MOOD_OPTIONS[topIndex].label;

  // 3. 近 7 天每日平均压力（下标 6 为今天）
  const todayStart = DateUtil.startOfDay(now);
  const dayMs = 24 * 60 * 60 * 1000;
  for (let d = 0; d < 7; d++) {
    const dayStart = todayStart - (6 - d) * dayMs;
    let daySum = 0;
    let dayCount = 0;
    for (let i = 0; i < n; i++) {
      const day = DateUtil.startOfDay(input.createdAt[i]);
      if (day === dayStart) {
        daySum += input.stresses[i];
        dayCount++;
      }
    }
    const item: WeekStressItem = {
      label: d === 6 ? '今天' : '周' + DateUtil.weekdayLabel(dayStart),
      dateText: DateUtil.formatMonthDay(dayStart),
      value: dayCount > 0 ? Math.round(daySum / dayCount * 10) / 10 : 0,
      hasData: dayCount > 0
    };
    stats.weekStress.push(item);
  }

  // 4. 连续打卡天数（从今天或昨天开始往前推）
  const daySet: Set<number> = new Set<number>();
  for (let i = 0; i < n; i++) {
    daySet.add(DateUtil.startOfDay(input.createdAt[i]));
  }
  let cursor = todayStart;
  if (!daySet.has(cursor)) {
    cursor = cursor - dayMs; // 今天还没打卡，则从昨天开始算
  }
  while (daySet.has(cursor)) {
    stats.streakDays++;
    cursor = cursor - dayMs;
  }

  // 5. 一句话总结：比较近 3 天与更早记录的平均压力
  let recentSum = 0;
  let recentCount = 0;
  let earlierSum = 0;
  let earlierCount = 0;
  for (let i = 0; i < n; i++) {
    if (input.createdAt[i] >= todayStart - 2 * dayMs) {
      recentSum += input.stresses[i];
      recentCount++;
    } else {
      earlierSum += input.stresses[i];
      earlierCount++;
    }
  }
  if (recentCount > 0 && earlierCount > 0) {
    const recentAvg = recentSum / recentCount;
    const earlierAvg = earlierSum / earlierCount;
    const diff = recentAvg - earlierAvg;
    if (diff <= -0.5) {
      stats.summary = '最近 3 天的压力比之前下降了 ' + Math.abs(diff).toFixed(1) + '，你的调节很有成效，继续保持！';
    } else if (diff >= 0.5) {
      stats.summary = '最近 3 天的压力比之前上升了 ' + diff.toFixed(1) + '，记得给自己安排一点放松时间。';
    } else {
      stats.summary = '最近的情绪整体比较平稳，继续留意自己的感受吧。';
    }
  } else {
    stats.summary = '已记录 ' + n + ' 条心情，最常出现的是「' + stats.topMood + '」。多记录几天可以看到压力变化趋势哦。';
  }

  stats.costMs = new Date().getTime() - begin;
  return stats;
}
