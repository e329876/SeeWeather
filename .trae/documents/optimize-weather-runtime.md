# 天气加载与后台更新核心优化计划

## Context

这是一个基于 RxJava 1、Retrofit 2 和 Android Support Library 的老 Android 天气项目。本轮目标是做有明确代码证据、低风险的稳定性与性能优化，而不是全面重写：

- `MainActivity` 的缓存反序列化和文件读取在主线程执行；缓存回退后还会再次写入缓存，可能延长旧数据有效期。
- 权限与天气请求订阅未保存，连续刷新或切换城市时旧请求可能覆盖新页面状态，页面销毁后仍可能回调 UI。
- 定位客户端销毁时只注销监听，未停止定位并释放客户端。
- `AutoUpdateService` 的后台网络订阅未统一管理，Service 销毁时也未统一退订定时任务；缓存写入同样发生在主线程。
- 现有 `Observable.concat(...).first(weather -> weather != null)` 能正确实现网络优先、失败回退缓存，且网络成功后不会继续发送旧缓存，应保留。

## 实施步骤

### 1. 优化主页面请求与缓存链路

修改 `app/src/main/java/com/xiecc/seeWeather/modules/main/ui/MainActivity.java`：

- 分别持有权限请求和天气请求的 `Subscription`，复用 `RxUtils.unsubscribe()`。
- 每次 `load()` 前取消上一次天气请求，再保存新订阅，避免连续下拉刷新、定位回调或切换城市产生并发旧请求。
- 保留网络请求中的 `onErrorReturn(null)` 以及总链路的 `concat + first(nonNull)`，确保网络异常和 API 空结果都能继续回退缓存。
- 缓存读取保留 `Observable.defer()`，增加 `subscribeOn(Schedulers.io())`，确保 `ACache.getAsObject()` 的文件读取和反序列化在 IO 线程执行。
- 在总链路复用 `RxUtils.rxSchedulerHelper()`，保证错误视图、列表、标题、通知和加载状态仍在主线程处理。
- 将缓存写入从共享 `observer.onNext()` 移到仅属于网络成功分支的 `doOnNext`；在网络结果切回 UI 前显式切换到 IO 线程执行。缓存回退分支不再重写缓存或延长有效期，原有自动更新时长规则保持不变。
- 保留现有 `doOnError`、`doOnNext`、`doOnTerminate` 的加载状态和错误提示行为；主动取消的旧请求不得结束新请求的 loading。

### 2. 补齐主页面生命周期释放

仍只修改 `MainActivity.java`：

- 在 `onDestroy()` 中退订权限与天气订阅。
- 对定位客户端依次执行 `stopLocation()`、注销监听和 `onDestroy()`。
- 保留现有持续定位及自动更新间隔，不擅自改成单次定位；定位成功/失败后的加载逻辑、城市选择和后台自动更新行为不变。
- 不修改 `BaseActivity`，避免把局部生命周期调整扩散到其他页面。

### 3. 修复后台自动更新服务的订阅与缓存线程

修改 `app/src/main/java/com/xiecc/seeWeather/modules/service/AutoUpdateService.java`：

- 保存天气网络订阅，在新一轮请求前取消旧请求，并在 Service 销毁时统一退订天气订阅和现有 `CompositeSubscription`。
- 将网络成功后的 `ACache.put()` 移到 IO 线程，再切回主线程更新通知；保留现有缓存有效期和通知内容。
- 为后台网络订阅补充明确错误处理，避免仅依赖全局 Rx 错误处理器。
- 不调整自动更新频率、Service 启动策略或通知行为。

### 4. 明确本轮不做的事项

- 不升级 Gradle、AGP、compileSdk、AndroidX、RxJava 或其他依赖，不处理 JCenter 仓库迁移。
- 不引入 Repository、RxLifecycle、协程或依赖注入，不为了局部修复重建架构。
- 不修改 `RetrofitSingleton` 的响应过滤/映射逻辑，不改变现有网络优先与缓存回退语义。
- 不添加无法覆盖实际 Android 行为的表面测试，也不修改无关 UI、文案和格式。

## 验证

### 构建与静态检查

- 检查最终差异仅包含上述两个 Java 文件，导入完整，无构建配置变化。
- 在具备 JDK 8、Android SDK 23、Build Tools 23.0.3 和旧依赖的环境中运行 `./gradlew :app:assembleDebug :app:testDebugUnitTest`。
- 若 legacy 工具链或旧仓库导致构建不可用，记录真实命令和首个关键错误，不顺手升级依赖来“修绿”；明确区分静态检查与已运行验证。

### 针对性回归

- 网络成功：只写一次缓存，UI 与通知显示最新数据，loading 正常结束。
- 网络失败且缓存有效：正常展示缓存，不写回缓存、不延长有效期，不显示错误页。
- 网络和缓存均无有效数据：保留错误视图、重试提示和 loading 收尾。
- 人为延迟城市 A 请求后切换城市 B：A 的迟到响应不得覆盖 B 的标题、列表或通知。
- 连续下拉刷新、定位回调和切换城市：不累积有效天气订阅，最新请求的 loading 不被旧请求提前关闭。
- 通过断点或线程名确认缓存读取/写入不在主线程，UI 与通知操作仍在主线程。
- 退出主页面后不再更新旧 UI 或收到定位回调；销毁后台 Service 后不再执行定时或天气回调。
- 授权、拒绝权限、定位失败和后台自动更新通知均保持原有可用行为。
