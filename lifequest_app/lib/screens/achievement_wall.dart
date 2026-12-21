import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class _LevelStyle {
  const _LevelStyle(this.label, this.size, this.color, this.deep);

  final String label;
  final double size;
  final Color color;
  final Color deep;
}

const List<_LevelStyle> _levels = [
  _LevelStyle('小成就', 68, Color(0xFFDDCBAD), Color(0xFF8A7251)),
  _LevelStyle('值得纪念', 80, Color(0xFFD8D4CA), Color(0xFF75716A)),
  _LevelStyle('重要时刻', 94, Color(0xFFE8C878), Color(0xFF8A6927)),
];

class AchievementWall extends StatelessWidget {
  const AchievementWall({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final list = [...store.achievements]
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('荣誉展览墙', style: AppText.h2),
                  SizedBox(height: 4),
                  Text('把做到的事挂起来，大小都算数。', style: AppText.small),
                ],
              ),
            ),
            InkPillButton(
              label: '添加',
              icon: 'plus',
              height: 38,
              expand: false,
              onTap: () => showAchievementEditor(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          child: _Wall(list: list),
        ),
        const SizedBox(height: 14),
        Text(
          list.isEmpty ? '第一枚奖牌，可以是一件很小的事。' : '点开任意一枚，看看它陪了你多久。',
          textAlign: TextAlign.center,
          style: AppText.tiny,
        ),
      ],
    );
  }
}

class _Wall extends StatelessWidget {
  const _Wall({required this.list});

  final List<Achievement> list;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EDDF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2D3B8)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _WallDotsPainter()),
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 38),
              child: Column(
                children: [
                  HandIcon('star', size: 34, color: AppColors.muted),
                  SizedBox(height: 12),
                  Text('墙上还空着，等你挂上第一枚。', style: AppText.small),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.start,
                spacing: 6,
                runSpacing: 16,
                children: [
                  for (final achievement in list)
                    _MedalTile(
                      achievement: achievement,
                      onTap: () => showAchievementDetail(context, achievement),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WallDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x142A2620);
    for (var x = 14.0; x < size.width; x += 22) {
      for (var y = 14.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), .9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MedalTile extends StatelessWidget {
  const _MedalTile({required this.achievement, required this.onTap});

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final level = _levels[achievement.level.clamp(0, 2)];
    final width = level.size + 20;

    return Pressable(
      onTap: onTap,
      scale: .95,
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            Container(width: 1.2, height: 12, color: const Color(0x552A2620)),
            SizedBox(
              width: width,
              height: level.size + 14,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 6,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.rotate(
                          angle: -.16,
                          child: Container(
                            width: 13,
                            height: 28,
                            decoration: BoxDecoration(
                              color:
                                  accentPalette[achievement.level %
                                      accentPalette.length],
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Transform.rotate(
                          angle: .16,
                          child: Container(
                            width: 13,
                            height: 28,
                            decoration: BoxDecoration(
                              color:
                                  accentPalette[(achievement.level + 1) %
                                      accentPalette.length],
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    child: Container(
                      width: level.size,
                      height: level.size,
                      decoration: BoxDecoration(
                        color: level.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF2A2620),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .12),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: level.size - 12,
                          height: level.size - 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .55),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              HandIcon(
                                'star-f',
                                size: level.size * .3,
                                color: level.deep,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                level.label,
                                style: TextStyle(
                                  fontSize: 8.5,
                                  color: level.deep,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              fmtDate(achievement.date),
              style: const TextStyle(fontSize: 8.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showAchievementDetail(
  BuildContext context,
  Achievement achievement,
) {
  final level = _levels[achievement.level.clamp(0, 2)];
  final days = daysSince(achievement.date);
  return showAppSheet(
    context,
    SheetShell(
      title: '这枚奖牌',
      subtitle: level.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: .9, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: level.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF2A2620),
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: HandIcon('star-f', size: 44, color: level.deep),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            achievement.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${fmtDateCn(achievement.date)} · 已经获得 $days 天',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
          if (achievement.note.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.paper.withValues(alpha: .7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                achievement.note,
                textAlign: TextAlign.center,
                style: AppText.body,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: OutlinePillButton(
                  label: '删掉',
                  icon: 'trash',
                  height: 44,
                  onTap: () async {
                    final confirmed = await showConfirm(
                      context,
                      title: '从墙上取下这枚奖牌？',
                      message: '「${achievement.title}」会被删除。',
                      confirmLabel: '取下来',
                    );
                    if (!confirmed || !context.mounted) return;
                    AppScope.read(context).deleteAchievement(achievement.id);
                    Navigator.of(context).pop();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkPillButton(
                  label: '改一改',
                  icon: 'pencil',
                  height: 44,
                  onTap: () {
                    Navigator.of(context).pop();
                    showAchievementEditor(context, achievement: achievement);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> showAchievementEditor(
  BuildContext context, {
  Achievement? achievement,
}) {
  return showAppSheet(context, _AchievementSheet(achievement: achievement));
}

class _AchievementSheet extends StatefulWidget {
  const _AchievementSheet({this.achievement});

  final Achievement? achievement;

  @override
  State<_AchievementSheet> createState() => _AchievementSheetState();
}

class _AchievementSheetState extends State<_AchievementSheet> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late DateTime _date;
  late int _level;

  bool get _isEdit => widget.achievement != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.achievement?.title ?? '');
    _note = TextEditingController(text: widget.achievement?.note ?? '');
    _date = widget.achievement?.date ?? dateOnly(DateTime.now());
    _level = widget.achievement?.level ?? 1;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: dateOnly(DateTime.now()),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showToast(context, '先写一下获得了什么');
      return;
    }
    final store = AppScope.read(context);
    final item = Achievement(
      id: widget.achievement?.id ?? newId('achv'),
      title: title,
      date: _date,
      note: _note.text.trim(),
      level: _level,
    );
    if (_isEdit) {
      store.updateAchievement(item);
    } else {
      store.addAchievement(item);
    }
    showToast(context, _isEdit ? '已经改好了' : '奖牌挂上墙啦');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: _isEdit ? '改一改这枚奖牌' : '挂一枚新奖牌',
      subtitle: '不用是很了不起的事，你自己觉得重要就好。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FieldBox(
            child: TextField(
              controller: _title,
              style: const TextStyle(fontSize: 14, color: AppColors.ink),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('比如：第一次一个人旅行'),
                hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('这件事的分量', style: AppText.group),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _levels.length; i++) ...[
                Expanded(
                  child: Pressable(
                    onTap: () => setState(() => _level = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _level == i
                            ? _levels[i].color
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _level == i ? AppColors.ink : AppColors.line2,
                        ),
                      ),
                      child: Column(
                        children: [
                          HandIcon(
                            'star-f',
                            size: 15,
                            color: _level == i
                                ? _levels[i].deep
                                : AppColors.muted,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _levels[i].label,
                            style: TextStyle(
                              fontSize: 10,
                              color: _level == i
                                  ? AppColors.ink
                                  : AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (i != _levels.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Pressable(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.line),
                  bottom: BorderSide(color: AppColors.line),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    '获得日期',
                    style: TextStyle(fontSize: 13.5, color: AppColors.ink),
                  ),
                  const Spacer(),
                  Text(fmtDate(_date), style: AppText.small),
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: HandIcon('chev', size: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _FieldBox(
            child: TextField(
              controller: _note,
              maxLines: 3,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: AppColors.ink,
              ),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('想补一句当时的心情吗？'),
                hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 18),
          InkPillButton(label: '挂上墙', icon: 'check', onTap: _save),
        ],
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}
