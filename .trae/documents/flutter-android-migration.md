# SeeWeather Flutter Android 功能等价迁移计划

## Context

用户希望将当前原生 Android 项目改造成 Flutter。现有工程包含完整天气展示、城市选择、定位、设置、通知和后台更新，但技术栈停留在 2016 年；直接删除旧工程会失去行为与资源参照。

本轮在 `/workspace/flutter_app` 新建独立 Flutter 项目，交付 Android 功能等价版，Dart 模型和业务逻辑保持跨平台；原 `/workspace/app` 保留，不删除或继续修改。沿用现有和风 x3 JSON 协议，不擅自切换新协议，也不使用样例数据冒充实时天气。

已确认：

- 天气入口及模型来自 `app/src/main/java/com/xiecc/seeWeather/component/ApiInterface.java` 和 `modules/main/domain/Weather.java`，外层字段为 `HeWeather data service 3.0`。
- 主页包含日夜折叠横幅、抽屉、下拉刷新、当前/逐小时/生活建议/未来预报四张卡片、详情弹窗和通知。
- 城市数据库 `app/src/main/res/raw/china_city.db` 包含 34 省、371 市，可无损复用。
- 两套天气图标、日夜背景等素材可从 `app/src/main/res/mipmap-xhdpi` 复用；启动背景位于 `mipmap-hdpi`。
- 默认城市为北京，默认自动更新 3 小时，0 表示禁止；设置还包括两套图标、通知常驻和清缓存。
- 当前环境没有 Flutter/Dart/Android SDK。旧天气 Host 经代理仍 TLS 连接失败，只能标记实时可用性未验证，不能据此认定服务已下线。

## 推荐架构

采用 `Repository + Provider/ChangeNotifier`，不引入 Bloc、RxDart、代码生成或复杂依赖注入。

- `provider`：状态和依赖注入。
- `dio`：HTTP、超时及请求取消。
- `shared_preferences`：设置及少量分城市 JSON 天气缓存。
- `geolocator`、`geocoding`：前台单次定位和系统地理编码，不使用后台定位。
- `workmanager`、`flutter_local_notifications`：Android 周期更新和天气通知。
- `package_info_plus`、`url_launcher`、`share_plus`：版本信息、外部链接和系统分享。

具体版本由安装后的稳定版 Flutter 解析并写入 `pubspec.lock`。不引入 sqflite：城市库一次性转换为 JSON asset。

## 实施步骤

### 1. 建立独立 Flutter 工程与工具链

- 在工作区外的临时目录安装稳定版 Flutter 和 Android SDK/cmdline-tools，使用现有兼容 JDK 17，不修改全局 Git 配置。
- 创建仅含 Android 平台的 `/workspace/flutter_app`，应用名保持“就看天气”；开发期使用独立 applicationId，避免覆盖旧应用。
- 配置 Flutter assets、Android 网络/定位/通知权限和通知小图标；移除旧版电话状态、存储、读取日志和后台定位等无关权限。
- 不修改旧工程的 Gradle 入口，也不把 Flutter 模块混入旧 Android 构建。

### 2. 迁移协议、城市数据与素材

关键新文件：

- `lib/models/weather.dart`：覆盖旧 `Weather.java` 的字段，手写 `fromJson/toJson`；容忍缺字段、null 和空预报列表，UI 不直接无判断访问首项。
- `lib/models/city.dart`、`lib/data/city_repository.dart`：省、市模型及 asset 加载。
- `assets/data/china_city.json`：使用工作区外的临时 Python 命令，以只读方式从旧 SQLite 按 `rowid` 顺序生成，保留 34/371 数量、中文和省属关系；运行时不依赖 Python 或 SQLite。
- `assets/images/`：复制两套天气图标、未知图标、日夜/城市/关于/启动背景、详情背景和建议图标。
- `lib/utils/weather_icons.dart`：集中处理“图标类型 + 天气文案”映射，未知天气回退 `none.png`。
- `lib/utils/city_name.dart`：保留旧 `Util.replaceCity()` 的城市后缀清理规则。

### 3. 实现配置、网络、缓存与状态

关键新文件：

- `lib/config/api_config.dart`：通过 `String.fromEnvironment` 读取 `HEWEATHER_API_HOST`、`HEWEATHER_API_KEY`、`FIR_LATEST_URL`、`FIR_API_TOKEN`；不复制旧 `C.java` 的真实 Key/Token，不输出带密钥 URL。
- `config/secrets.example.json`：只含占位值；`config/secrets.local.json` 加入 `.gitignore`。运行时通过 `--dart-define-from-file` 注入。
- `lib/data/weather_api.dart`：请求旧协议、校验外层数组与 `status == ok`，设置超时；缺少 Key 时给出明确配置错误，不发送伪实时请求。
- `lib/data/weather_cache.dart`：按规范化城市分别保存天气 JSON、拉取时间和有效期；旧 Java Serializable 缓存不做兼容。
- `lib/data/weather_repository.dart`：网络优先；网络、协议或配置失败时回退同城有效缓存；缓存结果明确标记来源，不能显示成刚更新的实时天气。网络成功但缓存写失败仍展示网络数据。
- `lib/controllers/weather_controller.dart`：管理 loading/success/cache/error 状态；取消旧 Dio 请求，并用递增请求序号和城市校验忽略迟到响应，防止切城后旧数据覆盖新页面或提前结束新请求 loading。
- `lib/data/settings_repository.dart`、`lib/controllers/settings_controller.dart`：持久化北京/图标/更新频率/通知设置，设置改变后立即反映到 UI 和后台调度。

### 4. 重建前台页面与交互

- `lib/pages/splash_page.dart`：保留约 1 秒启动过渡。
- `lib/pages/home_page.dart`、`lib/widgets/weather_cards.dart`：使用 `CustomScrollView + SliverAppBar` 还原因日夜变化的折叠横幅，使用 `RefreshIndicator`、抽屉、四张天气卡片和当前天气详情弹窗；字段缺失时局部显示 `--`，不让整页崩溃。
- `lib/pages/city_page.dart`：省 → 市两级导航，返回省份列表或回传所选城市并刷新主页。
- `lib/services/location_service.dart`：启动时请求前台定位权限；授权后单次定位并反解析城市，拒绝、超时或失败时提示并加载当前/默认城市。
- `lib/pages/settings_page.dart`：两套图标、0～24 小时更新频率、通知常驻、清缓存及状态反馈。
- `lib/pages/about_page.dart`：版本、项目介绍、检查更新、分享、Star、复制联系方式/作者信息和原有链接；点赞也可从主页打开。
- `lib/services/update_service.dart`：保留 Fir 更新检查及数值化版本比较；未配置或服务失败时不打断天气功能，并提示暂时无法检查。下载和项目链接通过 `url_launcher` 打开。
- `lib/main.dart`、`lib/app.dart`：组装依赖、主题和导航。

### 5. 迁移通知与后台更新

- `lib/services/notification_service.dart`：创建 Android 通知渠道，处理 Android 13+ 通知权限；固定通知 ID、点击打开主页，并将“常驻”映射为 ongoing/autoCancel 行为。通知权限被拒绝不影响天气展示。
- `lib/services/background_tasks.dart`：使用唯一 Workmanager 周期任务，设置变化时重注册，0 时取消；后台入口独立初始化依赖，只读取当前城市，不申请定位，仅本次实时网络成功时更新通知。
- 保留 1～24 小时设置语义，但不承诺精确定时：WorkManager 会受 Doze、厂商节电、网络约束和系统调度影响，不增加精确闹钟或保活权限。

## 验证

### 自动化检查

- 运行 Dart 格式检查、`flutter analyze` 和 `flutter test`。
- 模型测试：完整响应、缺字段、null、空数组、非 ok、错误 JSON。
- Repository 测试：网络成功、超时/HTTP/TLS 失败、缓存回退、过期/损坏缓存、写缓存失败、缺少配置。
- 竞态测试：北京请求 A 后切上海请求 B，B 先完成而 A 后到时，UI 必须保持上海；连续刷新不得累积状态。
- 城市测试：JSON 与 SQLite 的 34 省、371 市、顺序和省属关系一致；Dart asset 加载与两级选择正常。
- Widget 测试：loading、四卡片、缓存/错误状态、字段缺失、下拉刷新、详情、抽屉、设置和图标回退。
- 工具测试：数值版本比较及城市后缀清理；所有网络测试使用 fake，不把 fixture 放入正式运行数据。

### 构建与设备验收

- 工具链可用时执行 `flutter build apk --debug`，使用占位配置即可验证编译；实时运行再注入有效的私有配置。
- 有设备/模拟器时验证定位授权/拒绝、切城、离线缓存、清缓存、分享/外链、通知点击与常驻开关、后台任务重调度。
- 旧天气 Host 和 Key 只有在真实请求成功后才标记实时天气通过；Fir 更新服务同样单独验收。
- 若 Flutter/Android 工具链下载、Android licenses、旧天气服务或设备条件阻塞，记录真实命令和错误，不声称相应构建或功能已验证。

## 明确不做

- 不删除原 Android 工程，不迁移旧 Java 缓存，不在本轮升级新版和风协议。
- 不生成或验证 iOS 包，不申请后台定位、精确闹钟或保活权限。
- 不创建额外 CI、文档站点或无关架构设施；测试数据只存在于测试目录。
