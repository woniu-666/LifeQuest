import 'package:flutter/material.dart' hide Text;

import '../l10n/app_l10n.dart';
import '../l10n/ui_text.dart';

import '../theme.dart';
import 'common.dart';

/// 顶部「一键重置」按钮：点开后可以选择恢复示例数据或清空全部记录。
class ResetButton extends StatelessWidget {
  const ResetButton({
    super.key,
    required this.module,
    required this.onClear,
    required this.onRestore,
  });

  /// 模块名，用在弹层文案里，例如「运动健身」。
  final String module;

  /// 清空该模块的全部记录。
  final VoidCallback onClear;

  /// 恢复该模块的示例数据。
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: L10n.instance.t('$module 一键重置'),
      child: SoftIconButton(
        icon: 'refresh',
        size: 15,
        onTap: () => showModuleResetSheet(
          context,
          module: module,
          onClear: onClear,
          onRestore: onRestore,
        ),
      ),
    );
  }
}

/// 顶栏操作区：重置 + 页面菜单 + 回首页，和默认顶栏保持一致。
List<Widget> moduleTopActions(
  BuildContext context, {
  required String module,
  required VoidCallback onClear,
  required VoidCallback onRestore,
}) {
  return [
    ResetButton(module: module, onClear: onClear, onRestore: onRestore),
    const SizedBox(width: 7),
    SoftIconButton(icon: 'dots', onTap: () => showPageMenu(context)),
    const SizedBox(width: 7),
    SoftIconButton(
      icon: 'target',
      circle: true,
      onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
    ),
  ];
}

/// 模块重置弹层：两个选项，一个恢复演示数据，一个清零。
Future<void> showModuleResetSheet(
  BuildContext context, {
  required String module,
  required VoidCallback onClear,
  required VoidCallback onRestore,
}) async {
  await showAppSheet(
    context,
    SheetShell(
      title: '$module · 一键重置',
      subtitle: '只整理「$module」这一块，其他记录都不会动。',
      child: Column(
        children: [
          InkPillButton(
            label: '恢复示例数据',
            icon: 'refresh',
            height: 46,
            onTap: () {
              Navigator.of(context).pop();
              onRestore();
            },
          ),
          const SizedBox(height: 10),
          OutlinePillButton(
            label: '清空全部记录',
            icon: 'eraser',
            onTap: () async {
              Navigator.of(context).pop();
              final confirmed = await showConfirm(
                context,
                title: '清空$module？',
                message: '「$module」里的记录会全部清掉，之后还可以再点重置恢复示例数据。',
                confirmLabel: '清空',
              );
              if (!confirmed || !context.mounted) return;
              onClear();
            },
          ),
          const SizedBox(height: 14),
          const Text(
            '示例数据只是让页面不至于空着，随时可以换回自己的记录。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
        ],
      ),
    ),
  );
}
