# SeeWeather 改造为 Flutter 实现计划

## Context

现有 `/workspace` 是一个 2016 年的 Android 天气应用「就看天气」(SeeWeather)，基于 RxJava 1 + Retrofit 2 + 和风天气 v3 接口 + 高德定位 + Support Library，已无法用现代工具链构建（jcenter 停服、AGP 2.1.0/Gradle 2.10 过旧、SDK 缺失）。

用户要求将其改造成 Flutter 应用，已确认以下决策：

- 数据源：**和风 QWeather 新版 API**（v7 重构后的 RESTful 接口，需用户在控制台提供专属 API Host 与 API Key）
- 范围：**完整迁移**（首页天气卡片、逐小时/逐日预报、生活指数、空气质量、城市搜索、设置、通知、夜间模式、关于页）
- 定位：**geolocator**（跨平台，经纬度反查城市名）
- 平台：**Android + iOS**

预期产出：一个结构清晰、可编译运行、跨双端的 Flutter 天气应用，UI/功能对标原应用，天气数据源替换为可用的 QWeather 新版 API。

## 关键事实（已核实）

- QWeather 新版接口不再使用 `devapi.qweather.com/v7/weather/now`，而是 `https://{专属 API Host}/...`，认证用请求头 `X-QW-Api-Key`（或付费接口用 JWT）。
- 实时天气：`GET /weather/v1/current/{latitude}/{longitude}`，响应含 `condition{text,code}`、`temperature{value,unit}`、`feelsLike`、`humidity`(0~1)、`wind`、`pressure`、`visibility`、`cloudCover`、`uvIndex` 等。
- 逐日/逐小时预报、空气质量另有对应新版接口（路径以官方 weather-daily-forecast / weather-hourly-forecast / air-quality 文档为准）。
- 城市搜索/反查：`GET /geo/v2/city/lookup?location={名称|LocationID|经度,纬度}&range=cn`，返回 `location[]`（含 `name/id/lat/lon/adm1/adm2`）。
- 生活指数：`GET /v7/indices/1d?type={逗号分隔类型ID}&location={经度,纬度或LocationID}`，返回 `daily[]`（`type/name/level/category/text`）。类型映射：运动=1、洗车=2、穿衣=3、紫外线=5、旅游=6、舒适度=8、感冒=9。
- 原应用生活建议对应上述指数：舒适度(8)、洗车(2)、穿衣(3)、感冒(9)、运动(1)、旅游(6)、紫外线(5)。

## 技术选型

- Flutter stable + Dart 3。
- 状态管理：`provider`（轻量、够用）。
- 网络：`dio`（统一注入 `X-QW-Api-Key` 请求头，自动 Gzip）。
- 本地存储：`shared_preferences`（存设置 + 天气 JSON 缓存 + 过期时间戳）。
- 定位：`geolocator`。
- 通知：`flutter_local_notifications`。
- 天气图标：本地图标字体/Material 图标按 `condition.code` 映射，支持两套风格切换（对标原「两套图标」）。
- JSON：手写 `fromJson` 工厂（不引入 build_runner）。

## 项目结构

在 `/workspace/weather_flutter/` 新建 Flutter 项目，主要目录：

```
lib/
  main.dart
  app.dart                         # MaterialApp、路由、主题（日/夜）
  config/app_config.dart           # API Host / API Key 占位（用户后填）
  models/                          # weather / air_quality / life_index / city
  services/
    weather_api.dart               # 实时/逐日/逐小时/空气质量
    geo_api.dart                   # 城市搜索、经纬度反查
    indices_api.dart               # 生活指数
    location_service.dart          # geolocator 封装
    cache_service.dart             # shared_preferences 缓存读写 + 过期
    settings_service.dart          # 设置项读写
    notification_service.dart      # 本地通知
  providers/weather_provider.dart  # 状态：当前城市、天气、加载/错误态
  pages/
    splash_page.dart
    home_page.dart
    city_page.dart
    setting_page.dart
    about_page.dart
  widgets/                         # 当前天气卡、逐小时、逐日、生活指数、空气质量等
  theme/                           # 日间/夜间主题
  utils/                           # 天气 code→类型映射、城市名清洗
```

## 实施步骤

### 0. 环境准备
- 安装 Flutter stable SDK（下载官方 `storage.googleapis.com/flutter_infra_release`），配置 PATH，`flutter doctor` 确认 Android 工具链。
- 用 `flutter create --org com.xiecc.seeWeather weather_flutter` 初始化项目（含 android/ios 平台目录）。

### 1. 配置与依赖
- `pubspec.yaml` 增加：`provider`、`dio`、`shared_preferences`、`geolocator`、`flutter_local_notifications`。
- `app_config.dart` 定义 `apiHost`、`apiKey` 两个可配置常量，默认空；空 key 时走内置 Mock 数据（保证无 key 也能跑通 UI）。

### 2. 数据模型
- 按 QWeather 新版响应结构建 `Weather`（实时）、`DailyForecast`、`HourlyForecast`、`AirQuality`、`LifeIndex`、`CityLocation`，均手写 `fromJson`。
- 复刻原应用展示所需字段：当前温度/体感/天气/湿度/风/能见度/云量、逐小时温湿风、逐日最高最低/天气/风、AQI/PM2.5/PM10/类别、生活指数 level/category/text。

### 3. 服务层
- `geo_api.dart`：`searchCity(keyword)`（`range=cn`）、`reverseGeo(lat,lon)` 反查城市名。
- `weather_api.dart`：`current(lat,lon)`、`daily(lat,lon)`、`hourly(lat,lon)`、`air(lat,lon)`。
- `indices_api.dart`：`indices(location, types)`。
- `location_service.dart`：geolocator 获取经纬度（含权限/服务开关处理）。
- `cache_service.dart`：`saveWeather/loadWeather`，带时间戳与过期判断（过期时间沿用设置里的自动更新频率）。
- `settings_service.dart`：持久化城市、图标风格、更新频率、通知开关（对标原 `Setting` 字段）。

### 4. 状态管理
- `weather_provider.dart`：持有当前城市、加载/错误/数据状态，提供 `loadByCity`、`loadByLocation`、`refresh`，网络失败回退缓存（沿用原「网络优先、失败读缓存」语义）。

### 5. 页面与组件
- `splash_page`：启动 1 秒后进首页（对标 FirstActivity）。
- `home_page`：顶部 banner（按小时切日/夜）+ 当前天气卡 + 空气质量卡 + 逐小时（横向）+ 生活指数 + 逐日预报；下拉刷新。
- `city_page`：城市搜索框 + 热门城市（GeoAPI），选中返回城市名并触发加载。
- `setting_page`：图标风格切换、自动更新频率、清缓存、通知开关。
- `about_page`：关于信息。
- 组件拆分到 `widgets/`，复用 `utils/` 的天气 code 映射与城市名清洗。

### 6. 通知与夜间模式
- `notification_service.dart`：按设置的更新频率用 `flutter_local_notifications` 定时/周期通知，通知内容为城市 + 天气 + 温度（对标 AutoUpdateService）。
- 夜间模式：`theme/` 定义日/夜两套配色，首页根据当前小时自动切换。

### 7. 平台配置
- Android：`AndroidManifest.xml` 加定位权限（`ACCESS_COARSE/FINE_LOCATION`），通知渠道与后台任务声明。
- iOS：`Info.plist` 加 `NSLocationWhenInUseUsageDescription`，通知权限。

## 需要用户提供的信息

- QWeather 控制台的 **API Host**（形如 `xxx.qweatherapi.com`）与 **API Key**。代码中留占位，填入即可切到真实数据；未填时使用 Mock 数据先跑通 UI。

## 验证

- `flutter pub get` 成功、`flutter analyze` 无错误。
- `flutter test`：为 `weather_api` 的 JSON 解析、`utils` 的天气 code 映射、`cache_service` 过期逻辑写单元测试。
- `flutter build apk --debug` 编译通过（Android 侧真实验证）。
- iOS 侧：本沙箱为 Linux 无法构建，保证代码跨平台正确、`flutter analyze` 通过即可，真机验证需 macOS。
- 端到端：启动 → 定位或搜索城市 → 首页展示实时/逐小时/逐日/生活指数/空气质量 → 下拉刷新 → 切换设置 → 通知生效。

## 明确不做 / 风险

- 不做 iOS 实机构建（需 macOS）；不做 Windows/Web/桌面端。
- 生活指数与空气质量接口可能受 QWeather 订阅额度限制：接口返回无权限/超额时，对应卡片优雅降级隐藏，不影响其它卡片。
- 天气图标先采用图标字体 + code 映射，暂不复刻原项目全部 PNG 资源；如需像素级还原可后续补 assets。
