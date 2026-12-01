import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/controllers/settings_controller.dart';
import 'package:seeweather_flutter/controllers/weather_controller.dart';
import 'package:seeweather_flutter/data/weather_repository.dart';
import 'package:seeweather_flutter/pages/about_page.dart';
import 'package:seeweather_flutter/pages/city_page.dart';
import 'package:seeweather_flutter/pages/settings_page.dart';
import 'package:seeweather_flutter/services/background_tasks.dart';
import 'package:seeweather_flutter/services/location_service.dart';
import 'package:seeweather_flutter/services/notification_service.dart';
import 'package:seeweather_flutter/widgets/app_actions.dart';
import 'package:seeweather_flutter/widgets/weather_cards.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.autoLoad = true});

  final bool autoLoad;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late bool _initializing;

  @override
  void initState() {
    super.initState();
    _initializing = widget.autoLoad;
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_requestNotificationPermission());
        unawaited(_locateAndLoad());
      });
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      await context.read<NotificationService>().requestPermission();
    } on Object {
      // Notification permission must never block weather loading.
    }
  }

  Future<void> _locateAndLoad() async {
    final settings = context.read<SettingsController>();
    final location = await context.read<LocationService>().locateCity();
    if (!mounted) return;
    if (location.success) {
      await settings.setCityName(location.city!);
    } else if (location.message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(location.message!)));
    }
    if (!mounted) return;
    setState(() => _initializing = false);
    await _loadCurrent();
    if (!mounted) return;
    try {
      await BackgroundTasks.configure(settings.autoUpdateHours);
    } on Object {
      // The setting remains persisted and can be scheduled again later.
    }
  }

  Future<void> _loadCurrent({bool showMessage = false}) async {
    final settings = context.read<SettingsController>();
    final controller = context.read<WeatherController>();
    final notifications = context.read<NotificationService>();
    final messenger = ScaffoldMessenger.of(context);
    await controller.load(settings.cityName, cacheMaxAge: settings.cacheMaxAge);
    if (!mounted || controller.city != settings.cityName) return;
    final result = controller.result;
    if (controller.status == WeatherLoadStatus.success && result != null) {
      if (result.source == WeatherSource.network) {
        try {
          await notifications.showWeather(
            result.weather,
            settings.cityName,
            ongoing: settings.notificationOngoing,
          );
        } on Object {
          // A denied notification permission does not affect the weather UI.
        }
      }
      if (showMessage) {
        messenger.showSnackBar(
          SnackBar(content: Text(result.isCache ? '已加载有效缓存' : '天气加载完毕')),
        );
      }
    } else if (showMessage) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(controller.error?.toString() ?? '天气加载失败'),
          action: SnackBarAction(label: '重试', onPressed: () => _loadCurrent()),
        ),
      );
    }
  }

  Future<void> _chooseCity() async {
    final city = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (context) => const CityPage()));
    if (!mounted || city == null) return;
    await context.read<SettingsController>().setCityName(city);
    if (!mounted) return;
    await _loadCurrent(showMessage: true);
  }

  void _openSettings() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (context) => const SettingsPage()));
  }

  void _openAbout() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (context) => const AboutPage()));
  }

  String _formatTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) =>
      Consumer2<SettingsController, WeatherController>(
        builder: (context, settings, controller, child) {
          final result = controller.result;
          final weather = result?.weather;
          final city = weather?.basic?.city ?? settings.cityName;
          final hour = DateTime.now().hour;
          final isNight = hour < 6 || hour > 18;
          return Scaffold(
            drawer: _WeatherDrawer(
              city: settings.cityName,
              isNight: isNight,
              onChooseCity: () {
                Navigator.of(context).pop();
                _chooseCity();
              },
              onSettings: () {
                Navigator.of(context).pop();
                _openSettings();
              },
              onShare: shareApp,
              onAbout: () {
                Navigator.of(context).pop();
                _openAbout();
              },
            ),
            floatingActionButton: FloatingActionButton(
              tooltip: '点赞',
              onPressed: () => showProjectStarDialog(context),
              child: const Icon(Icons.favorite_border),
            ),
            body: RefreshIndicator(
              onRefresh: () => _loadCurrent(showMessage: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 220,
                    foregroundColor: Colors.white,
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(city),
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            isNight
                                ? 'assets/images/sunset.png'
                                : 'assets/images/sunrise.png',
                            fit: BoxFit.cover,
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.black12, Colors.black54],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (weather == null)
                    SliverFillRemaining(
                      child: _initializing || controller.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _WeatherError(
                              message: controller.error?.toString() ?? '尚未加载天气',
                              onRetry: _loadCurrent,
                            ),
                    )
                  else ...[
                    if (result!.isCache)
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                          padding: const EdgeInsets.all(12),
                          color: Colors.orange.shade50,
                          child: Text(
                            '当前为离线缓存，拉取时间：${_formatTime(result.fetchedAt)}',
                          ),
                        ),
                      ),
                    if (controller.error != null)
                      SliverToBoxAdapter(
                        child: ListTile(
                          leading: const Icon(Icons.cloud_off),
                          title: Text(controller.error.toString()),
                          trailing: TextButton(
                            onPressed: _loadCurrent,
                            child: const Text('重试'),
                          ),
                        ),
                      ),
                    SliverList.list(
                      children: buildWeatherCards(
                        weather,
                        settings.iconType,
                        onCurrentTap: () => showWeatherDetails(
                          context,
                          weather,
                          settings.iconType,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 72)),
                  ],
                ],
              ),
            ),
          );
        },
      );
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function({bool showMessage}) onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/erro.png', width: 120, height: 120),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh),
            label: const Text('重新加载'),
          ),
        ],
      ),
    ),
  );
}

class _WeatherDrawer extends StatelessWidget {
  const _WeatherDrawer({
    required this.city,
    required this.isNight,
    required this.onChooseCity,
    required this.onSettings,
    required this.onShare,
    required this.onAbout,
  });

  final String city;
  final bool isNight;
  final VoidCallback onChooseCity;
  final VoidCallback onSettings;
  final VoidCallback onShare;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) => Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                isNight
                    ? 'assets/images/header_back_night.png'
                    : 'assets/images/header_back_day.png',
              ),
              fit: BoxFit.cover,
            ),
          ),
          child: const Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              '就看天气',
              style: TextStyle(color: Colors.white, fontSize: 26),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: const Text('选择城市'),
          subtitle: Text(city),
          onTap: onChooseCity,
        ),
        ListTile(
          leading: const Icon(Icons.settings_outlined),
          title: const Text('设置'),
          onTap: onSettings,
        ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: const Text('分享'),
          onTap: onShare,
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('关于'),
          onTap: onAbout,
        ),
      ],
    ),
  );
}
