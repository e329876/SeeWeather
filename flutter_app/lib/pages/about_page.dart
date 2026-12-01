import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:seeweather_flutter/services/update_service.dart';
import 'package:seeweather_flutter/widgets/app_actions.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();
  bool _checking = false;

  Future<void> _checkUpdate() async {
    if (_checking) return;
    setState(() => _checking = true);
    final messenger = ScaffoldMessenger.of(context);
    final updates = context.read<UpdateService>();
    try {
      final info = await _packageInfo;
      final release = await updates.checkLatest();
      if (!mounted) return;
      if (compareVersions(release.displayVersion, info.version) > 0) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('发现新版 ${release.name ?? '就看天气'}'),
            content: Text(
              '版本号：${release.displayVersion}\n\n${release.changelog ?? '暂无更新说明'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
              if (release.downloadUrl != null)
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    openExternal(this.context, release.downloadUrl!);
                  },
                  child: const Text('下载'),
                ),
            ],
          ),
        );
      } else {
        messenger.showSnackBar(const SnackBar(content: Text('已经是最新版本')));
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('关于')),
    body: ListView(
      children: [
        Container(
          height: 150,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/header_about.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: const Center(
            child: Text(
              '就看天气',
              style: TextStyle(color: Colors.white, fontSize: 30),
            ),
          ),
        ),
        const _AboutSection('就看天气'),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('应用介绍'),
          onTap: () => openExternal(context, projectReadmeUrl),
        ),
        FutureBuilder<PackageInfo>(
          future: _packageInfo,
          builder: (context, snapshot) => ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: const Text('当前版本'),
            subtitle: Text('就看天气 Version-${snapshot.data?.version ?? '--'}'),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('开源项目致谢'),
                content: const Text(
                  '原应用使用了 Google Support Design、Gson、RxJava、RxAndroid、'
                  'Retrofit、Glide 和 SystemBarTint。Flutter 版本同时感谢 Flutter '
                  '及其开放插件生态。',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('关闭'),
                  ),
                ],
              ),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.system_update_alt),
          title: const Text('检查更新'),
          trailing: _checking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: _checkUpdate,
        ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: const Text('推荐给朋友'),
          onTap: shareApp,
        ),
        ListTile(
          leading: const Icon(Icons.star_outline),
          title: const Text('点赞'),
          subtitle: const Text('给个 Star，鼓励作者'),
          onTap: () => showProjectStarDialog(context),
        ),
        ListTile(
          leading: const Icon(Icons.coffee_outlined),
          title: const Text('打赏'),
          subtitle: const Text('复制作者支付宝账号'),
          onTap: () => copyText(context, authorAlipay),
        ),
        const _AboutSection('关于作者'),
        ListTile(
          title: const Text('个人博客'),
          subtitle: const Text(authorBlog),
          onTap: () => copyText(context, authorBlog),
        ),
        ListTile(
          title: const Text('我的 Github'),
          subtitle: const Text(authorGithub),
          onTap: () => copyText(context, authorGithub),
        ),
        ListTile(
          title: const Text('邮箱'),
          subtitle: const Text(authorEmail),
          onTap: () => copyText(context, authorEmail),
        ),
        const _AboutSection('版权'),
        const ListTile(title: Text('数据来源'), subtitle: Text('和风天气预报接口服务')),
        const ListTile(title: Text('定位'), subtitle: Text('系统定位与地理编码服务')),
        const ListTile(
          title: Text('素材来源'),
          subtitle: Text('图片素材来源于网络，版权属于原作者'),
        ),
        ListTile(
          title: const Text('License'),
          subtitle: const Text('Apache License, Version 2.0'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: '就看天气',
            applicationLegalese: 'Copyright 2016 HugoXie\nLicensed under the Apache License, Version 2.0.',
          ),
        ),
      ],
    ),
  );
}

class _AboutSection extends StatelessWidget {
  const _AboutSection(this.title);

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
