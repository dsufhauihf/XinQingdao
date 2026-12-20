/**
 * 每日贴士服务：通过 HTTP 请求本地 Python Mock 服务器
 * 请求失败时由调用方切换到离线兜底数据
 */
import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Constants } from '../common/Constants';
import { TipItem, TipResponse } from '../model/TipData';
import { hilog } from '@kit.PerformanceAnalysisKit';

/** HTTP 请求结果 */
export class TipResult {
  /** 请求是否成功 */
  ok: boolean = false;
  /** 接口返回的列表是否为空 */
  empty: boolean = false;
  tips: TipItem[] = [];
  /** 失败原因（展示给用户） */
  message: string = '';
}

export class TipService {
  /** 请求 /api/tips?empty=1 可模拟“空数据”场景用于测试 */
  static async fetchTips(): Promise<TipResult> {
    const result = new TipResult();
    const url: string = Constants.MOCK_BASE_URL + '/api/tips';
    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json' },
        connectTimeout: 3000,
        readTimeout: 3000,
        expectDataType: http.HttpDataType.STRING
      });
      if (response.responseCode !== 200) {
        result.message = '服务返回异常状态码：' + response.responseCode;
      } else {
        const text = response.result as string;
        const data = JSON.parse(text) as TipResponse;
        if (data.code === 0 && data.tips !== undefined) {
          result.ok = true;
          result.tips = data.tips;
          result.empty = data.tips.length === 0;
        } else {
          result.message = '接口数据格式不正确';
        }
      }
    } catch (err) {
      const e = err as BusinessError;
      result.message = '网络请求失败（' + e.code + '）：' + (e.message !== undefined ? e.message : '未知错误');
      hilog.warn(0x0001, 'TipService', '请求 %{public}s 失败: %{public}s', url, result.message);
    } finally {
      httpRequest.destroy();
    }
    return result;
  }
}
