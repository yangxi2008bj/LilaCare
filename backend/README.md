# LilaCare API（后端）

Python **FastAPI** 服务：为 App 提供 **成长曲线 + 饮食上下文** 的智能分析接口。

## 运行

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

文档：<http://localhost:8000/docs>

## 环境变量

| 变量 | 说明 |
|------|------|
| `OPENAI_API_KEY` | 若设置，则 `/api/v1/analyze-growth` 优先走 OpenAI（默认模型可用 `OPENAI_MODEL` 覆盖） |
| 未设置 | 使用内置 **启发式** 解读，便于离线/无密钥开发 |

## 接口

- `GET /health` — 健康检查
- `POST /api/v1/analyze-growth` — 请求体见 `app/schemas.py`

## 与客户端联调

- **Android 模拟器**：Flutter 默认请求 `http://10.0.2.2:8000`
- **真机**：将电脑与手机同一局域网，编译时使用  
  `flutter run --dart-define=API_BASE=http://192.168.x.x:8000`
