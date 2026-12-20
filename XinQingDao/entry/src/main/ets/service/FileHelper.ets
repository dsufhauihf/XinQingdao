/**
 * 文件管理封装（fileIo）：把心情日记导出为沙箱中的文本备份文件，并读取预览
 */
import { fileIo as fs } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { MoodRecord } from '../model/MoodRecord';
import { DateUtil } from '../common/Theme';
import { stressLevelText } from '../model/MoodRecord';

const BACKUP_FILE_NAME: string = 'mood_backup.txt';

export class FileHelper {
  /** 备份文件的完整沙箱路径 */
  static getBackupPath(context: common.UIAbilityContext): string {
    return context.filesDir + '/' + BACKUP_FILE_NAME;
  }

  /** 把记录拼装成可读的备份文本 */
  static buildBackupText(list: MoodRecord[]): string {
    const lines: string[] = [];
    lines.push('====================================');
    lines.push('  心晴岛 · 心情日记备份');
    lines.push('====================================');
    lines.push('导出时间：' + DateUtil.formatDateTime(new Date().getTime()));
    lines.push('记录数量：' + list.length + ' 条');
    lines.push('');
    for (let i = 0; i < list.length; i++) {
      const r = list[i];
      lines.push('------------------------------------');
      lines.push('[' + (i + 1) + '] ' + r.emoji + ' ' + r.mood + '  |  ' + DateUtil.formatDateTime(r.createdAt));
      lines.push('压力值：' + r.stress + '/10（' + stressLevelText(r.stress) + '）');
      lines.push('情绪标签：' + (r.tags.length > 0 ? r.tags : '无'));
      lines.push('心情日记：' + r.diary);
    }
    lines.push('------------------------------------');
    lines.push('');
    lines.push('—— 心晴岛：愿你的每一天都有好天气 ——');
    return lines.join('\n');
  }

  /**
   * 保存备份文件：使用 OpenMode.CREATE | TRUNC 覆盖写入
   * @returns 备份文件路径
   */
  static async saveBackup(context: common.UIAbilityContext, list: MoodRecord[]): Promise<string> {
    const path = FileHelper.getBackupPath(context);
    const content = FileHelper.buildBackupText(list);
    const file = fs.openSync(path, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    try {
      fs.writeSync(file.fd, content);
    } finally {
      fs.closeSync(file);
    }
    return path;
  }

  /** 读取备份文件内容；文件不存在返回空字符串 */
  static async readBackup(context: common.UIAbilityContext): Promise<string> {
    const path = FileHelper.getBackupPath(context);
    if (!fs.accessSync(path)) {
      return '';
    }
    return fs.readTextSync(path);
  }

  /** 备份文件是否存在 */
  static hasBackup(context: common.UIAbilityContext): boolean {
    return fs.accessSync(FileHelper.getBackupPath(context));
  }

  /** 备份文件大小（字节），不存在返回 0 */
  static getBackupSize(context: common.UIAbilityContext): number {
    const path = FileHelper.getBackupPath(context);
    if (!fs.accessSync(path)) {
      return 0;
    }
    return fs.statSync(path).size;
  }
}
