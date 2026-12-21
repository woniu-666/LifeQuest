import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../app_scope.dart';
import '../data/app_store.dart';
import '../data/auth_store.dart';
import '../l10n/app_language.dart';
import '../l10n/locale_store.dart';
import '../routes.dart';
import '../services/data_exporter.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/art_title.dart';
import '../widgets/common.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final auth = context.watch<AuthStore>();
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 24,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _MeHeader(),
                    const SizedBox(height: 16),
                    _ProfileCard(
                      store: store,
                      username: auth.currentUser ?? '',
                      onEdit: () => _editName(context, store),
                      onAvatar: () => showAvatarPicker(context, store),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .5),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE1DACA)),
                      ),
                      child: Column(
                        children: [
                          _MeRow(
                            icon: 'user',
                            label: '个人资料',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.profile),
                          ),
                          const Hairline(),
                          _MeRow(
                            icon: 'gear',
                            label: '设置',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.settings),
                          ),
                          const Hairline(),
                          _MeRow(
                            icon: 'info',
                            label: '关于',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.about),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Padding(
                      padding: EdgeInsets.only(top: 26, bottom: 0),
                      child: Text(
                        '所有记录默认保存在本地，\n每个账号各有一份，不会上传。',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.8,
                          color: AppColors.muted,
                          letterSpacing: .3,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 12, bottom: 6),
                      child: Text(
                        'LIFEQUEST · 人生副本 v1.0',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.1,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _editName(BuildContext context, AppStore store) async {
    final controller = TextEditingController(text: store.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          '怎么称呼你？',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(hintText: L10n.instance.t('写一个喜欢的名字')),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消', style: TextStyle(color: AppColors.gray)),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text(
              '保存',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    store.setUserName(name);
    showToast(context, '以后就叫你「$name」了');
  }
}

class _MeHeader extends StatelessWidget {
  const _MeHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArtTitle('我的', english: 'Me'),
            SizedBox(height: 6),
            Text('自己的副本，自己写', style: AppText.sub),
          ],
        ),
        Positioned(
          right: 4,
          top: 5,
          child: Transform.rotate(
            angle: .15,
            child: const HandIcon('star', size: 18, color: Color(0xFFC0B79E)),
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.store,
    required this.username,
    required this.onEdit,
    required this.onAvatar,
  });

  final AppStore store;
  final String username;
  final VoidCallback onEdit;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1DACA)),
      ),
      child: Row(
        children: [
          Pressable(
            onTap: onAvatar,
            scale: .94,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.lavenderSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: PetAvatar(
                      kind: store.avatarKind,
                      index: store.avatarIndex,
                      size: 54,
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.line2),
                    ),
                    child: const Center(
                      child: HandIcon(
                        'pencil',
                        size: 11,
                        color: AppColors.ink2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.userName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  username.isEmpty
                      ? 'UID ${store.uid}'
                      : '@$username · UID ${store.uid}',
                  style: AppText.tiny,
                ),
                const SizedBox(height: 4),
                const Text(
                  '从 2025 年春天开始记录',
                  style: TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Pressable(
            onTap: onEdit,
            scale: .9,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line2),
              ),
              child: const Center(
                child: HandIcon('pencil', size: 14, color: AppColors.ink2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeRow extends StatelessWidget {
  const _MeRow({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            HandIcon(icon, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
            ),
            const Spacer(),
            const HandIcon('chev', size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class ProfileInfoPage extends StatelessWidget {
  const ProfileInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final auth = context.watch<AuthStore>();
    return PageScaffold(
      title: '个人资料',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
        children: [
          PaperCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Pressable(
                  onTap: () => showAvatarPicker(context, store),
                  scale: .95,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: const BoxDecoration(
                          color: AppColors.lavenderSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: PetAvatar(
                            kind: store.avatarKind,
                            index: store.avatarIndex,
                            size: 70,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 25,
                          height: 25,
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.line2),
                          ),
                          child: const Center(
                            child: HandIcon(
                              'pencil',
                              size: 12,
                              color: AppColors.ink2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  store.userName,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.currentUser == null
                      ? 'UID ${store.uid}'
                      : '@${auth.currentUser} · UID ${store.uid}',
                  style: AppText.tiny,
                ),
                const SizedBox(height: 10),
                const Text('一个把生活慢慢收进手账的人。', style: AppText.small),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _InfoRow(label: '昵称', value: store.userName),
                const Hairline(),
                _InfoRow(label: '账号', value: auth.currentUser ?? '本地用户'),
                const Hairline(),
                _InfoRow(label: 'UID', value: store.uid),
                const Hairline(),
                const _InfoRow(label: '密码', value: '只存加盐摘要 · 无法还原'),
                const Hairline(),
                const _InfoRow(label: '开始记录', value: '2025 年春天'),
                const Hairline(),
                const _InfoRow(label: '数据位置', value: '本地 · 未上传'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '点头像就能换一个，内置 16 个手绘头像。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
        ],
      ),
    );
  }
}

/// 头像选择：内置猫狗各 8 个，点一下立即保存。
Future<void> showAvatarPicker(BuildContext context, AppStore store) async {
  await showAppSheet(
    context,
    SheetShell(
      title: '换一个头像',
      subtitle: '挑一只今天最像你的小动物。',
      scrollable: true,
      child: _AvatarPicker(store: store),
    ),
  );
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final kind in const ['cat', 'dog'])
              for (var i = 0; i < 8; i++)
                Pressable(
                  onTap: () {
                    AppScope.read(context).setAvatar(kind, i);
                    Navigator.of(context).pop();
                  },
                  scale: .9,
                  child: PetAvatar(
                    kind: kind,
                    index: i,
                    size: 58,
                    ring: store.avatarKind == kind && store.avatarIndex == i,
                  ),
                ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          '选好之后会一直保留，下次打开还是这一只。',
          textAlign: TextAlign.center,
          style: AppText.tiny,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.gray),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 11.5, color: AppColors.ink2),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final auth = context.watch<AuthStore>();
    final username = auth.currentUser ?? '';

    return PageScaffold(
      title: '设置',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
        children: [
          const SectionLabel('语言'),
          const SizedBox(height: 8),
          PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                for (var i = 0; i < AppLanguage.values.length; i++) ...[
                  _LanguageRow(language: AppLanguage.values[i]),
                  if (i != AppLanguage.values.length - 1) const Hairline(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionLabel('账号'),
          const SizedBox(height: 8),
          PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _InfoLine(
                  label: '当前账号',
                  value: username.isEmpty ? '本地用户' : '@$username',
                ),
                const Hairline(),
                _InfoLine(label: 'UID', value: store.uid),
                const Hairline(),
                const _InfoLine(label: '密码保存', value: '只存加盐摘要 · 无法还原'),
                const Hairline(),
                _SettingsAction(
                  label: '退出登录',
                  subtitle: '数据会留在这台设备，重新登录还能接着用',
                  icon: 'chev',
                  onTap: () => _logout(context, auth, store),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionLabel('提醒'),
          const SizedBox(height: 8),
          PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                _SwitchRow(
                  label: '通知提醒',
                  subtitle: '默认关闭，想开的时候再开',
                  value: store.notificationsEnabled,
                  onChanged: store.setNotifications,
                ),
                const Hairline(),
                _SwitchRow(
                  label: '每日一句',
                  subtitle: '在创意栏目显示一张句子卡片',
                  value: store.dailyReminder,
                  onChanged: store.setDailyReminder,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionLabel('数据'),
          const SizedBox(height: 8),
          PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HandIcon('star', size: 17, color: AppColors.gray),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '轻量配置和每日记录都存在本地，\n每个账号各有一份，互不打扰。',
                          style: AppText.small,
                        ),
                      ),
                    ],
                  ),
                ),
                const Hairline(),
                _SettingsAction(
                  label: '保存数据到文件',
                  subtitle: '在应用文档目录里留一份 JSON 备份',
                  icon: 'download',
                  onTap: () async {
                    final json = store.exportJson();
                    final name =
                        'lifequest_${username.isEmpty ? 'local' : username}_'
                        '${DateTime.now().millisecondsSinceEpoch}';
                    final path = await saveDataFile(json, name);
                    if (!context.mounted) return;
                    if (path != null) {
                      showToast(context, '已经保存到 $path');
                      return;
                    }
                    await Clipboard.setData(ClipboardData(text: json));
                    if (!context.mounted) return;
                    showToast(context, '网页版暂不能写文件，已经把 JSON 复制好了');
                  },
                ),
                const Hairline(),
                _SettingsAction(
                  label: '复制数据到剪贴板',
                  subtitle: '想贴到哪里都行',
                  icon: 'copy',
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: store.exportJson()),
                    );
                    if (!context.mounted) return;
                    showToast(context, '数据已经复制到剪贴板');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '这里没有连续打卡，也没有红点催促。\n想记的时候再记，就很好。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
        ],
      ),
    );
  }

  Future<void> _logout(
    BuildContext context,
    AuthStore auth,
    AppStore store,
  ) async {
    final confirmed = await showConfirm(
      context,
      title: '要退出登录吗？',
      message: '记录会留在这台设备上，下次登录还能接着用。',
      confirmLabel: '退出登录',
    );
    if (!confirmed || !context.mounted) return;
    await store.flush();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    await auth.logout();
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 11.5, color: AppColors.gray),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.tiny),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final selected = LocaleStore.instance.language == language;
    return Pressable(
      onTap: () => LocaleStore.instance.setLanguage(language),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Text(
              language.label,
              translate: false,
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.ink,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (language != AppLanguage.en) ...[
              const SizedBox(width: 8),
              Text(language.englishLabel, style: AppText.tiny),
            ],
            const Spacer(),
            if (selected)
              const HandIcon('check', size: 16, color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}

class _SettingsAction extends StatelessWidget {
  const _SettingsAction({
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.icon = 'download',
  });

  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.tiny),
              ],
            ),
            const Spacer(),
            HandIcon(icon, size: 18, color: AppColors.gray),
          ],
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '关于',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
        children: [
          const SizedBox(height: 24),
          Center(
            child: SvgPicture.asset(
              'assets/illustrations/pet_empty.svg',
              width: 230,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'LifeQuest · 人生副本',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '人生是自由书写的专属副本。\n不打卡，不催促，只把喜欢的生活留下来。',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
          const SizedBox(height: 28),
          const PaperCard(
            padding: EdgeInsets.all(18),
            child: Column(
              children: [
                _AboutLine(label: '版本', value: 'v1.2.0'),
                Hairline(),
                _AboutLine(label: '数据', value: '本地优先 · 按账号分开'),
                Hairline(),
                _AboutLine(label: '适配', value: 'iOS / Android / Windows'),
                Hairline(),
                _AboutLine(label: '句子来源', value: '一言 hitokoto.cn'),
                Hairline(),
                _AboutLine(label: '地图来源', value: 'Esri World Street Map'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '句子与地图瓦片来自网络，其余记录都保存在本地；\n片单和种子数据为演示内容。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
          const SizedBox(height: 22),
          const Text(
            '谢谢你把生活的一部分放在这里。',
            textAlign: TextAlign.center,
            style: AppText.tiny,
          ),
        ],
      ),
    );
  }
}

class _AboutLine extends StatelessWidget {
  const _AboutLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.gray),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 11, color: AppColors.ink2),
          ),
        ],
      ),
    );
  }
}
