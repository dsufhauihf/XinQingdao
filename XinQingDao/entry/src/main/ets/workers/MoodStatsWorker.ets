/**
 * Worker 子线程：接收主线程发送的心情记录数据，在后台完成统计计算后回传
 * 对应技术要求第 10 项（Worker 多线程处理业务任务并回传主线程）
 */
import { ErrorEvent, MessageEvents, ThreadWorkerGlobalScope, worker } from '@kit.ArkTS';
import { StatsInput, MoodStats, computeStats } from '../model/StatsModel';

/** Worker 计算异常时回传的结构 */
export interface WorkerErrorMsg {
  error: string;
}

const workerPort: ThreadWorkerGlobalScope = worker.workerPort;

workerPort.onmessage = (e: MessageEvents) => {
  try {
    const input = e.data as StatsInput;
    const stats: MoodStats = computeStats(input);
    workerPort.postMessage(stats);
  } catch (err) {
    const message: string = err instanceof Error ? err.message : 'Worker 统计计算失败';
    const errMsg: WorkerErrorMsg = { error: message };
    workerPort.postMessage(errMsg);
  }
};

workerPort.onmessageerror = (e: MessageEvents) => {
  console.error('MoodStatsWorker onmessageerror: ' + JSON.stringify(e));
};

workerPort.onerror = (e: ErrorEvent) => {
  console.error('MoodStatsWorker onerror: ' + e.message);
};
