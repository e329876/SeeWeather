import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/controllers/settings_controller.dart';
import 'package:seeweather_flutter/controllers/weather_controller.dart';
import 'package:seeweather_flutter/data/weather_cache.dart';
import 'package:seeweather_flutter/services/background_tasks.dart';
import 'package:seeweather_flutter/services/notification_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _changeFrequency(BuildContext context, int? value) async {
    if (value == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final settings = context.read<SettingsController>();
    await settings.setAutoUpdateHours(value);
    try {
      await BackgroundTasks.configure(value);
      messenger.showSnackBar(
        SnackBar(content: Text(value == 0 ? '已禁止后台刷新' : '后台刷新已设为每 $value 小时')),
      );
    } on Object {
      messenger.showSnackBar(const SnackBar(content: Text('设置已保存，后台调度暂不可用')));
    }
  }

  Future<void> _changeNotification(BuildContext context, bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    final settings = context.read<SettingsController>();
    final result = context.read<WeatherController>().result;
    final notifications = context.read<NotificationService>();
    await settings.setNotificationOngoing(value);
    if (result == null) return;
    try {
      await notifications.showWeather(
        result.weather,
        settings.cityName,
        ongoing: value,
      );
    } on Object {
      messenger.showSnackBar(
        const SnackBar(content: Text('通知设置已保存，通知权限可能未开启')),
      );
    }
  }

  Future<void> _clearCache(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final cache = context.read<WeatherCache>();
    try {
      await cache.clear();
      messenger.showSnackBar(const SnackBar(content: Text('天气缓存已清除')));
    } on Object {
      messenger.showSnackBar(const SnackBar(content: Text('缓存清除失败，请重试')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('设置')),
    body: Consumer<SettingsController>(
      builder: (context, settings, child) => ListView(
        children: [
          const _SectionTitle('界面'),
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: const Text('更换天气图标'),
            subtitle: Text(settings.iconType == 0 ? '图标一' : '图标二'),
            trailing: DropdownButton<int>(
              value: settings.iconType,
              items: const [
                DropdownMenuItem(value: 0, child: Text('图标一')),
                DropdownMenuItem(value: 1, child: Text('图标二')),
              ],
              onChanged: (value) {
                if (value != null) settings.setIconType(value);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('自动刷新频率'),
            subtitle: const Text('后台任务受系统节电策略影响'),
            trailing: DropdownButton<int>(
              value: settings.autoUpdateHours,
              items: List.generate(
                25,
                (value) => DropdownMenuItem(
                  value: value,
                  child: Text(value == 0 ? '禁止' : '$value 小时'),
                ),
              ),
              onChanged: (value) => _changeFrequency(context, value),
            ),
          ),
          const _SectionTitle('系统'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('通知栏常驻'),
            subtitle: const Text('关闭后可手动划走天气通知'),
            value: settings.notificationOngoing,
            onChanged: (value) => _changeNotification(context, value),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('清除天气缓存'),
            subtitle: const Text('不会清除城市和设置'),
            onTap: () => _clearCache(context),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'WorkManager 不保证精确定时；后台刷新只读取当前城市，不进行定位。',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Text(
      title,
      style: TextStyle(color: Theme.of(context).colorScheme.primary),
    ),
  );
}
