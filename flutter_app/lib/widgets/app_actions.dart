import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const projectUrl = 'https://github.com/xcc3641/SeeWeather';
const projectReadmeUrl =
    'https://github.com/xcc3641/SeeWeather/blob/master/README.md';
const shareText = '欢迎使用“就看天气”，希望每天都是好心情。项目地址：$projectUrl';
const authorAlipay = 'xcc3641@163.com';
const authorBlog = 'http://imxie.cc';
const authorGithub = 'https://github.com/xcc3641';
const authorEmail = 'Hugo3641@gmail.com';

Future<void> openExternal(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      messenger.showSnackBar(const SnackBar(content: Text('无法打开链接')));
    }
  } on Object {
    messenger.showSnackBar(const SnackBar(content: Text('无法打开链接')));
  }
}

Future<void> copyText(BuildContext context, String value) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: value));
  messenger.showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
}

Future<void> shareApp() =>
    SharePlus.instance.share(ShareParams(text: shareText));

Future<void> showProjectStarDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: const Text('点赞'),
    content: const Text('去项目地址给作者一个 Star，鼓励作者继续维护。'),
    actions: [
      TextButton(
        onPressed: () {
          Navigator.of(dialogContext).pop();
          copyText(context, projectUrl);
        },
        child: const Text('复制链接'),
      ),
      FilledButton(
        onPressed: () {
          Navigator.of(dialogContext).pop();
          openExternal(context, projectUrl);
        },
        child: const Text('打开项目'),
      ),
    ],
  ),
);
