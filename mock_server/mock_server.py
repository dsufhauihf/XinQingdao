#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
心晴岛 · 本地 Mock 服务器
仅使用 Python 标准库，无需安装任何依赖。

启动：
    python mock_server/mock_server.py
默认监听 0.0.0.0:8765：
    GET /api/tips            返回每日贴士列表 { code, date, tips }
    GET /api/tips?empty=1    返回空列表（用于测试「暂无贴士」空状态）
    GET /health              健康检查
"""
import datetime
import json
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

HOST = "0.0.0.0"
PORT = 8765

TIPS = [
    {
        "id": 1,
        "title": "给 worry 设个“专属时间”",
        "content": "每天给自己留 15 分钟“担心时间”，把焦虑的事写下来；其他时间冒出来的担心，就告诉自己“留到那时候再想”。",
        "tag": "学业减压",
        "mood": "焦虑",
    },
    {
        "id": 2,
        "title": "今天也辛苦了",
        "content": "情绪没有好坏，难过只是在提醒你：有些需要还没被照顾到。试着对自己说一句“我现在很难过，这没关系”。",
        "tag": "自我关怀",
        "mood": "难过",
    },
    {
        "id": 3,
        "title": "三分钟呼吸空间",
        "content": "停下手里的事，闭眼做三次缓慢的深呼吸，把注意力放到脚底与地面的接触感上，然后继续手头的事。",
        "tag": "放松技巧",
        "mood": "一般",
    },
    {
        "id": 4,
        "title": "把开心存进“银行”",
        "content": "记录下今天让你嘴角上扬的一件小事，哪怕只是一杯好喝的奶茶，以后翻出来看会很有力量。",
        "tag": "积极情绪",
        "mood": "开心",
    },
    {
        "id": 5,
        "title": "海边的 4-7-8 呼吸法",
        "content": "吸气 4 秒、屏息 7 秒、呼气 8 秒，重复 4 轮。呼气比吸气长，能帮身体从紧张切换到放松。",
        "tag": "放松技巧",
        "mood": "平静",
    },
    {
        "id": 6,
        "title": "把大任务拆成“下一步”",
        "content": "别问自己“怎么才能做完”，只问“下一步最小的一步是什么”，然后只做那一步。",
        "tag": "学业减压",
        "mood": "焦虑",
    },
]


class Handler(BaseHTTPRequestHandler):
    server_version = "XinQingDaoMock/1.0"

    def _send_json(self, data, status=200):
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        parsed = urlparse(self.path)
        query = parse_qs(parsed.query)
        path = parsed.path.rstrip("/") or "/"

        if path == "/api/tips":
            today = datetime.date.today()
            if query.get("empty", ["0"])[0] in ("1", "true", "yes"):
                tips = []
            else:
                # 根据日期轮换排序，让每天的贴士略有不同
                start = today.toordinal() % len(TIPS)
                tips = [TIPS[(start + i) % len(TIPS)] for i in range(4)]
            self._send_json({"code": 0, "date": today.isoformat(), "tips": tips})
            self._log(parsed.path + ("?" + parsed.query if parsed.query else ""), len(tips))
        elif path == "/health":
            self._send_json({"code": 0, "status": "ok"})
            self._log(parsed.path, None)
        else:
            self._send_json({"code": 404, "message": "not found"}, status=404)
            self._log(parsed.path, None)

    def _log(self, path, count):
        extra = "" if count is None else " -> {} tips".format(count)
        print("[{}] GET {}{}".format(datetime.datetime.now().strftime("%H:%M:%S"), path, extra), flush=True)

    def log_message(self, fmt, *args):
        # 静默默认访问日志，使用上面的简洁日志
        pass


def main():
    port = PORT
    if len(sys.argv) > 1:
        try:
            port = int(sys.argv[1])
        except ValueError:
            print("端口参数无效：{}".format(sys.argv[1]), file=sys.stderr)
            sys.exit(1)
    server = ThreadingHTTPServer((HOST, port), Handler)
    print("心晴岛 Mock 服务器已启动：http://127.0.0.1:{}/api/tips".format(port))
    print("模拟器请使用 http://10.0.2.2:{}/api/tips ；按 Ctrl+C 停止".format(port))
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n正在关闭 Mock 服务器…")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
