# 心晴岛（XinQingDao）

HarmonyOS 课程大作业：大学生情绪自助与减压应用。

- 开发环境：DevEco Studio 5.0+，HarmonyOS SDK API 12（`compatibleSdkVersion: 5.0.0(12)`）
- 包名：`com.xinqingdao.app`

## 功能

| 模块 | 说明 | 状态 |
| --- | --- | --- |
| 首页 | 问候语、每日贴士（来自 Mock 服务）、心情记录卡片、空状态 | 已完成（第 1 批） |
| 情绪打卡 | 选择情绪、标签、文字记录并保存 | 已完成（第 1 批） |
| 心情日记 | 历史列表、统计、详情编辑与删除 | 占位页，待完善 |
| 设置 | 应用设置 | 占位页，待完善 |
| 放松空间 | 放松能力入口（`RelaxAbility`） | 占位页，待完善 |
| 白噪音 / 呼吸训练 / 文章 | 放松空间子页面 | 占位页，待完善 |

> 占位页目前仅显示「待完善」，用于验证路由可达且不闪退。

## 目录结构

```
.
├── XinQingDao/                 # DevEco Studio 工程
│   ├── AppScope/
│   └── entry/src/main/
│       ├── ets/
│       │   ├── common/         # 常量、主题
│       │   ├── components/     # 通用组件
│       │   ├── model/          # 数据模型
│       │   ├── pages/          # 页面
│       │   ├── relaxability/   # 放松空间 Ability
│       │   ├── service/        # 网络 / 存储服务
│       │   └── workers/        # 统计 Worker
│       └── resources/
└── mock_server/
    └── mock_server.py          # 本地 Mock 服务（仅用 Python 标准库）
```

## 运行

### 1. 启动 Mock 服务

```bash
python mock_server/mock_server.py
```

默认监听 `0.0.0.0:8765`：

| 接口 | 说明 |
| --- | --- |
| `GET /api/tips` | 返回每日贴士列表 `{ code, date, tips }` |
| `GET /api/tips?empty=1` | 返回空列表（测试空状态） |
| `GET /health` | 健康检查 |

App 默认请求 `http://10.0.2.2:8765`（模拟器访问宿主机的地址），见 `entry/src/main/ets/common/Constants.ets`。若使用真机，请改成电脑的局域网 IP。

### 2. 运行 App

用 DevEco Studio 打开 `XinQingDao` 目录，连接模拟器或真机后点击 **Run**（首次会自动签名）。

### 命令行编译（可选）

```bash
cd XinQingDao
export NODE_HOME="E:/DevEco Studio/tools/node"
export DEVECO_SDK_HOME="E:/DevEco Studio/sdk"
"$NODE_HOME/node.exe" "E:/DevEco Studio/tools/hvigor/bin/hvigorw.js" \
  --mode module -p product=default -p module=entry@default -p buildMode=debug assembleHap --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`（未签名）。
