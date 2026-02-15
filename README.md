# LilaCare - 婴儿成长记录 App

记录宝宝的体重、身高、里程碑等成长数据的 Flutter 应用。

## 功能规划

- 📊 体重/身高/头围记录与图表展示
- 📅 成长里程碑记录
- 📷 成长照片相册
- 💉 疫苗接种提醒
- 📈 与 WHO 生长标准对比

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── app/                      # 应用层
│   ├── app.dart              # 根组件、主题、路由配置
│   └── router/
│       └── app_router.dart    # 路由定义
├── core/                     # 核心层（常量、主题、工具）
│   ├── constants/
│   └── theme/
├── features/                 # 功能层（按功能模块划分）
│   ├── home/
│   ├── growth/
│   ├── milestones/
│   ├── album/
│   ├── vaccination/
│   ├── baby_info/
│   └── settings/
├── data/                     # 数据层
│   └── models/
└── shared/                   # 共享层（可复用组件、服务）
```

## 依赖说明

| 依赖 | 用途 |
|------|------|
| provider | 状态管理 |
| http | 网络请求（如需云端同步） |
| fl_chart | 成长曲线图表 |
| shared_preferences | 轻量级本地配置 |
| sqflite | 本地数据库存储 |
| path_provider | 获取应用目录路径 |
| intl | 日期时间格式化 |
| image_picker | 选择成长照片 |
| go_router | 声明式路由 |
| flutter_slidable | 滑动操作（删除/编辑） |
| cached_network_image | 图片缓存 |

## 开始使用

1. 确保已安装 [Flutter](https://flutter.dev/docs/get-started/install)
2. 运行 `flutter pub get` 安装依赖
3. 运行 `flutter run` 启动应用
