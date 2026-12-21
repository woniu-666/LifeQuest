import 'package:flutter/material.dart' hide Text;

import '../l10n/app_l10n.dart';
import '../l10n/ui_text.dart';

/// 全局提示通道与异常收集，保证出问题时用户能看到一句人话。
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

abstract final class AppErrors {
  static void report(Object error, [StackTrace? stack]) {
    debugPrint('LifeQuest error: $error');
    if (stack != null) debugPrintStack(stackTrace: stack);
    final messenger = appMessengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('遇到一点小问题，已经记下来了，可以继续慢慢来。'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: L10n.instance.t('知道啦'),
            textColor: Colors.white,
            onPressed: () => messenger.hideCurrentSnackBar(),
          ),
        ),
      );
  }
}
