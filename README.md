# LilaCare

记录 **0–2 岁**婴幼儿 **饮食** 与 **生长曲线**，并通过独立后端接入 **AI 成长分析**（火山方舟 / OpenAI 兼容协议）的应用。

采用 **前后端分离** 架构：Flutter 客户端（iOS / Android / Web）只负责界面与本地数据，所有大模型调用集中在 `backend/` 的 FastAPI 服务，客户端通过 `API_BASE` 指向后端。

## 仓库结构

```
LilaCare/
├── lib/          # Flutter 前端（业务代码）
├── android/      # Android 工程（含图标、权限、明文 HTTP 调试）
├── ios/          # iOS 工程（Runner.xcodeproj/xcworkspace、图标、权限）
├── web/          # Web 输出
├── backend/      # 独立后端 FastAPI（AI 成长分析）
└── README.md
```

| 目录 | 说明 |
|------|------|
| **`lib/`** | Flutter **前端**：`app/`（路由）、`features/`（业务分模块）、`data/`（模型与 API）、`providers/`（`LilaCareStore`）、`core/`（主题与 `app_config.dart`） |
| **`android/`** | Android 工程；`applicationId=com.lilacare.lila_care`，`label=LilaCare`，多密度 `mipmap` 图标，权限：网络 / 相机 / 存储 |
| **`ios/`** | iOS 工程；`PRODUCT_BUNDLE_IDENTIFIER=com.lilacare.lila_care`，`CFBundleDisplayName=LilaCare`，全尺寸 `AppIcon`，权限：相机 / 相册 |
| **`web/`** | Web 输出 |
| **`backend/`** | **后端** FastAPI：健康检查、成长分析接口（火山方舟 / OpenAI，缺 Key 时回退启发式解读） |

## 功能概览

- **首页**：月龄展示、今日进餐次数、快捷记饮食 / 记生长  
- **饮食**：母乳 / 配方 / 辅食 / 点心 / 饮水 快速打卡  
- **生长**：体重趋势折线（`fl_chart`）、历史列表  
- **洞察**：调用后端生成解读（无 Key 时为规则摘要）  
- **更多**：里程碑、相册、疫苗、设置；支持清除本地档案  

数据默认 **仅存本机**（SharedPreferences）。

## 启动前端

先安装依赖：

```bash
flutter pub get
```

### iOS

```bash
cd ios && pod install && cd ..
flutter run -d ios
# 或用 Xcode 打开 ios/Runner.xcworkspace 运行 / 打包
```

### Android

```bash
flutter run -d android
# 或打包：flutter build apk
```

### 指定后端地址

客户端默认地址见 `lib/core/config/app_config.dart`（Web→`localhost:8001`，Android 模拟器→`10.0.2.2:8000`，其余→`localhost:8000`）。真机连电脑时用局域网 IP 覆盖：

```bash
flutter run --dart-define=API_BASE=http://192.168.1.3:8000
```

## 启动后端

见 [backend/README.md](backend/README.md)。凭证放在 `backend/.env`（已被 `.gitignore` 忽略，不入库）。

## 架构说明

前后端通过 HTTP JSON 契约解耦，可独立开发、部署与替换：

- **前端**：`lib/data/api/growth_analysis_api.dart` 打包全量档案数据 POST 到后端；界面按响应 `source`（`openai` / `heuristic`）区分「智能解读 / 基础解读」。
- **后端**：`app/schemas.py`（请求/响应契约）+ `app/services/growth_analysis.py`（大模型调用与启发式回退），便于替换更强模型或对接数据规范。

## App 配置一览

| 项 | Android | iOS |
|----|---------|-----|
| App 名称 | `LilaCare`（Manifest `label`） | `LilaCare`（`CFBundleDisplayName`） |
| 包名 / Bundle ID | `com.lilacare.lila_care` | `com.lilacare.lila_care` |
| 图标 | `res/mipmap-*/ic_launcher.png`（5 档密度） | `Assets.xcassets/AppIcon`（全尺寸） |
| 权限 | 网络 / 相机 / 存储 | 相机 / 相册 |
| 本地 HTTP 调试 | `usesCleartextTraffic=true` | ATS `NSAllowsLocalNetworking` |

## 免责声明

应用内与接口返回的文本 **不能替代医疗诊断**，如有健康问题请咨询专业儿科医生。
