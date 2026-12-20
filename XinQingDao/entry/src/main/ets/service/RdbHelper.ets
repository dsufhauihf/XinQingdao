/**
 * 关系型数据库（relationalStore）封装：心情打卡记录的 增 / 删 / 改 / 查
 */
import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { MoodRecord } from '../model/MoodRecord';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0x0001;
const TAG: string = 'RdbHelper';

const STORE_CONFIG: relationalStore.StoreConfig = {
  name: 'xinqingdao.db',
  securityLevel: relationalStore.SecurityLevel.S1
};

const CREATE_TABLE_SQL: string = 'CREATE TABLE IF NOT EXISTS mood_record (' +
  'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
  'mood TEXT NOT NULL, ' +
  'emoji TEXT NOT NULL, ' +
  'stress INTEGER NOT NULL, ' +
  'tags TEXT NOT NULL, ' +
  'diary TEXT NOT NULL, ' +
  'created_at INTEGER NOT NULL)';

const COLUMNS: string[] = ['id', 'mood', 'emoji', 'stress', 'tags', 'diary', 'created_at'];

export class RdbHelper {
  private static store: relationalStore.RdbStore | null = null;
  private static initPromise: Promise<void> | null = null;

  /** 初始化数据库与数据表（可重复调用，只会真正初始化一次） */
  static init(context: common.UIAbilityContext): Promise<void> {
    if (RdbHelper.store !== null) {
      return Promise.resolve();
    }
    if (RdbHelper.initPromise === null) {
      RdbHelper.initPromise = RdbHelper.doInit(context);
    }
    return RdbHelper.initPromise;
  }

  private static async doInit(context: common.UIAbilityContext): Promise<void> {
    try {
      const s = await relationalStore.getRdbStore(context, STORE_CONFIG);
      await s.executeSql(CREATE_TABLE_SQL);
      RdbHelper.store = s;
      hilog.info(DOMAIN, TAG, '数据库初始化成功');
    } catch (err) {
      RdbHelper.initPromise = null;
      throw new Error('数据库初始化失败：' + JSON.stringify(err));
    }
  }

  private static getStore(): relationalStore.RdbStore {
    if (RdbHelper.store === null) {
      throw new Error('数据库尚未初始化');
    }
    return RdbHelper.store;
  }

  private static toBucket(record: MoodRecord): relationalStore.ValuesBucket {
    const bucket: relationalStore.ValuesBucket = {
      'mood': record.mood,
      'emoji': record.emoji,
      'stress': record.stress,
      'tags': record.tags,
      'diary': record.diary,
      'created_at': record.createdAt
    };
    return bucket;
  }

  /** 新增一条记录，返回自增主键 */
  static async add(record: MoodRecord): Promise<number> {
    const rowId = await RdbHelper.getStore().insert('mood_record', RdbHelper.toBucket(record));
    hilog.info(DOMAIN, TAG, '新增记录 rowId=%{public}d', rowId);
    return rowId;
  }

  /** 查询全部记录，按时间倒序 */
  static async queryAll(): Promise<MoodRecord[]> {
    const predicates = new relationalStore.RdbPredicates('mood_record');
    predicates.orderByDesc('created_at');
    const resultSet = await RdbHelper.getStore().query(predicates, COLUMNS);
    const list: MoodRecord[] = [];
    while (resultSet.goToNextRow()) {
      list.push(RdbHelper.readRow(resultSet));
    }
    resultSet.close();
    return list;
  }

  /** 按主键查询单条记录 */
  static async queryById(id: number): Promise<MoodRecord | null> {
    const predicates = new relationalStore.RdbPredicates('mood_record');
    predicates.equalTo('id', id);
    const resultSet = await RdbHelper.getStore().query(predicates, COLUMNS);
    let record: MoodRecord | null = null;
    if (resultSet.goToNextRow()) {
      record = RdbHelper.readRow(resultSet);
    }
    resultSet.close();
    return record;
  }

  /** 按心情筛选，按时间倒序 */
  static async queryByMood(mood: string): Promise<MoodRecord[]> {
    const predicates = new relationalStore.RdbPredicates('mood_record');
    predicates.equalTo('mood', mood).orderByDesc('created_at');
    const resultSet = await RdbHelper.getStore().query(predicates, COLUMNS);
    const list: MoodRecord[] = [];
    while (resultSet.goToNextRow()) {
      list.push(RdbHelper.readRow(resultSet));
    }
    resultSet.close();
    return list;
  }

  /** 修改记录（按 id） */
  static async update(record: MoodRecord): Promise<number> {
    const predicates = new relationalStore.RdbPredicates('mood_record');
    predicates.equalTo('id', record.id);
    return await RdbHelper.getStore().update(RdbHelper.toBucket(record), predicates);
  }

  /** 删除记录（按 id） */
  static async remove(id: number): Promise<number> {
    const predicates = new relationalStore.RdbPredicates('mood_record');
    predicates.equalTo('id', id);
    return await RdbHelper.getStore().delete(predicates);
  }

  /** 记录总数 */
  static async count(): Promise<number> {
    const resultSet = await RdbHelper.getStore().querySql('SELECT COUNT(*) AS cnt FROM mood_record');
    let total = 0;
    if (resultSet.goToNextRow()) {
      total = resultSet.getLong(resultSet.getColumnIndex('cnt'));
    }
    resultSet.close();
    return total;
  }

  private static readRow(resultSet: relationalStore.ResultSet): MoodRecord {
    const record = new MoodRecord();
    record.id = resultSet.getLong(resultSet.getColumnIndex('id'));
    record.mood = resultSet.getString(resultSet.getColumnIndex('mood'));
    record.emoji = resultSet.getString(resultSet.getColumnIndex('emoji'));
    record.stress = resultSet.getLong(resultSet.getColumnIndex('stress'));
    record.tags = resultSet.getString(resultSet.getColumnIndex('tags'));
    record.diary = resultSet.getString(resultSet.getColumnIndex('diary'));
    record.createdAt = resultSet.getLong(resultSet.getColumnIndex('created_at'));
    return record;
  }
}
