# LilaCare

记录 **0–2 岁**婴幼儿 **饮食** 与 **生长曲线**，并可通过后端接入 **AI 成长分析** 的 Flutter 应用。

## 仓库结构

| 目录 | 说明 |
|------|------|
| **`lib/`** | Flutter **前端**（Material 3、底部导航、本地持久化） |
| **`android/`** | Android 工程（已配置调试期明文 HTTP，便于联调本地 API） |
| **`ios/`** / **`web/`** / **`windows/`** | 各端 Flutter 输出 |
| **`backend/`** | **后端** FastAPI：健康检查、成长分析接口（可选 OpenAI） |

## 功能概览

- **首页**：月龄展示、今日进餐次数、快捷记饮食 / 记生长  
- **饮食**：母乳 / 配方 / 辅食 / 点心 / 饮水 快速打卡  
- **生长**：体重趋势折线（`fl_chart`）、历史列表  
- **洞察**：调用后端生成解读（无 Key 时为规则摘要）  
- **更多**：里程碑、相册、疫苗、设置；支持清除本地档案  

数据默认 **仅存本机**（SharedPreferences）。

## 启动前端

```bash
flutter pub get
flutter run
```

指定 API 地址（例如真机连电脑）：

```bash
flutter run --dart-define=API_BASE=http://192.168.1.3:8000
```

## 启动后端

见 [backend/README.md](backend/README.md)。

## 架构说明

- **前端**：`app/`（路由）、`features/`（按业务分模块）、`data/`（模型与 API）、`providers/`（`LilaCareStore`）、`core/`（主题与配置）  
- **后端**：`app/schemas.py` + `app/services/growth_analysis.py`，便于替换为更强模型或对接医院数据规范  

## 免责声明

应用内与接口返回的文本 **不能替代医疗诊断**，如有健康问题请咨询专业儿科医生。
