/**
 * 「心晴岛」治愈海岛风视觉规范：雾蓝 + 薄荷绿 + 暖奶白
 */
export class Theme {
  static readonly BG_TOP: string = '#DFF3F4';
  static readonly BG_MID: string = '#F3FAF7';
  static readonly BG_BOTTOM: string = '#FDF8F1';

  static readonly PRIMARY: string = '#4FAEB8';
  static readonly PRIMARY_DEEP: string = '#2F8894';
  static readonly MINT: string = '#8FD3C8';
  static readonly MINT_LIGHT: string = '#E3F5F1';
  static readonly WARM: string = '#FFD9A0';
  static readonly WARM_DEEP: string = '#F5A65B';
  static readonly DANGER: string = '#E57373';

  static readonly TEXT_MAIN: string = '#29434E';
  static readonly TEXT_SUB: string = '#6B8791';
  static readonly TEXT_LIGHT: string = '#9BB1B9';
  static readonly CARD_BG: string = '#FFFFFF';
  static readonly LINE: string = '#E6EFF1';
  static readonly MASK: string = '#F2F7F8';

  static readonly SHADOW: string = '#1A3A7A8A';
}

/** 时间格式化工具 */
export class DateUtil {
  private static pad(n: number): string {
    return n < 10 ? '0' + n : '' + n;
  }

  /** 2026-12-16 14:05 */
  static formatDateTime(ts: number): string {
    const d = new Date(ts);
    return d.getFullYear() + '-' + DateUtil.pad(d.getMonth() + 1) + '-' + DateUtil.pad(d.getDate()) +
      ' ' + DateUtil.pad(d.getHours()) + ':' + DateUtil.pad(d.getMinutes());
  }

  /** 12-16 */
  static formatMonthDay(ts: number): string {
    const d = new Date(ts);
    return DateUtil.pad(d.getMonth() + 1) + '-' + DateUtil.pad(d.getDate());
  }

  /** 14:05 */
  static formatTime(ts: number): string {
    const d = new Date(ts);
    return DateUtil.pad(d.getHours()) + ':' + DateUtil.pad(d.getMinutes());
  }

  /** 判断两个时间戳是否同一天 */
  static isSameDay(a: number, b: number): boolean {
    const da = new Date(a);
    const db = new Date(b);
    return da.getFullYear() === db.getFullYear() && da.getMonth() === db.getMonth() && da.getDate() === db.getDate();
  }

  /** 某天 0 点的时间戳 */
  static startOfDay(ts: number): number {
    const d = new Date(ts);
    d.setHours(0, 0, 0, 0);
    return d.getTime();
  }

  /** 星期几中文 */
  static weekdayLabel(ts: number): string {
    const names: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return names[new Date(ts).getDay()];
  }

  /** 秒数 -> mm:ss */
  static formatSeconds(sec: number): string {
    const m = Math.floor(sec / 60);
    const s = sec % 60;
    return DateUtil.pad(m) + ':' + DateUtil.pad(s);
  }

  /** 根据当前小时返回问候语 */
  static greeting(): string {
    const h = new Date().getHours();
    if (h < 6) {
      return '夜深了';
    } else if (h < 11) {
      return '早上好';
    } else if (h < 14) {
      return '中午好';
    } else if (h < 18) {
      return '下午好';
    }
    return '晚上好';
  }
}
