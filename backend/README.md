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

在 `backend/.env`（不入库）中配置。**方舟（ARK_*）优先，OpenAI（OPENAI_*）兜底**；两者都缺时使用内置**启发式**解读，便于离线/无密钥开发。

| 变量 | 说明 | 默认 |
|------|------|------|
| `ARK_API_KEY` / `OPENAI_API_KEY` | 大模型密钥，设置后 `/api/v1/analyze-growth` 走大模型 | 无（回退启发式） |
| `ARK_MODEL` / `OPENAI_MODEL` | 模型或方舟 Endpoint ID | `doubao-1-5-pro-32k-250115` |
| `ARK_BASE_URL` / `OPENAI_BASE_URL` | 兼容 OpenAI 协议的 API 地址 | `https://ark.cn-beijing.volces.com/api/v3` |

`.env` 示例：

```bash
ARK_API_KEY=你的方舟APIKey
ARK_MODEL=ep-xxxxxxxxxxxx        # 方舟 Endpoint ID
ARK_BASE_URL=https://ark.cn-beijing.volces.com/api/v3
```

## 接口

- `GET /health` — 健康检查
- `POST /api/v1/analyze-growth` — 请求体见 `app/schemas.py`

## 与客户端联调

- **Android 模拟器**：Flutter 默认请求 `http://10.0.2.2:8000`
- **真机**：将电脑与手机同一局域网，编译时使用  
  `flutter run --dart-define=API_BASE=http://192.168.x.x:8000`
