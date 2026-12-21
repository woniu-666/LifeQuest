import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class AnniversaryList extends StatelessWidget {
  const AnniversaryList({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final list = [...store.anniversaries];
    list.sort((a, b) {
      final da = a.yearly ? daysUntilNext(a.date) : 100000 + daysSince(a.date);
      final db = b.yearly ? daysUntilNext(b.date) : 100000 + daysSince(b.date);
      return da.compareTo(db);
    });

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
                  Text('纪念日', style: AppText.h2),
                  SizedBox(height: 4),
                  Text('把重要的日子留下来，等它一年一年回来。', style: AppText.small),
                ],
              ),
            ),
            InkPillButton(
              label: '添加',
              icon: 'plus',
              height: 38,
              expand: false,
              onTap: () => showAnniversaryEditor(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (list.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line),
            ),
            child: const Column(
              children: [
                HandIcon('node', size: 32, color: AppColors.muted),
                SizedBox(height: 12),
                Text('还没有纪念日', style: AppText.small),
                SizedBox(height: 4),
                Text('相遇、搬家、第一次做某件事，都可以。', style: AppText.tiny),
              ],
            ),
          )
        else
          for (final item in list) ...[
            _AnniversaryCard(
              item: item,
              onTap: () => showAnniversaryEditor(context, anniversary: item),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 12),
        const Text(
          '每年重复的纪念日会自动计算下一次。',
          textAlign: TextAlign.center,
          style: AppText.tiny,
        ),
      ],
    );
  }
}

class _AnniversaryCard extends StatelessWidget {
  const _AnniversaryCard({required this.item, required this.onTap});

  final Anniversary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = accentPalette[item.colorIndex % accentPalette.length];
    final days = item.yearly ? daysUntilNext(item.date) : daysSince(item.date);
    final next = nextAnniversaryDate(item.date);
    final ordinal = next.year - item.date.year;
    final isToday = item.yearly && days == 0;
    final progress = item.yearly ? (1 - days / 365).clamp(0.0, 1.0) : 1.0;

    final subtitle = item.yearly
        ? (isToday ? '今天就是第 $ordinal 个纪念日' : '第 $ordinal 个纪念日 · 还有 $days 天')
        : '从这一天起，已经 $days 天';

    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isToday
              ? AppColors.butter.withValues(alpha: .34)
              : Colors.white.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isToday ? AppColors.ink : const Color(0xFFE1DACA),
            width: isToday ? 1.3 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .4),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${item.date.month} 月',
                    style: const TextStyle(fontSize: 9, color: AppColors.ink2),
                  ),
                  Text(
                    two(item.date.day),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TagChip(item.yearly ? '每年' : '仅此一天'),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isToday ? AppColors.ink : AppColors.gray,
                      height: 1.5,
                    ),
                  ),
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.tiny,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      value: progress.toDouble(),
                      strokeWidth: 3,
                      backgroundColor: AppColors.line,
                      color: color,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  if (item.yearly)
                    Text(
                      '$days',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    )
                  else
                    const HandIcon('star-f', size: 13, color: AppColors.ink2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showAnniversaryEditor(
  BuildContext context, {
  Anniversary? anniversary,
}) {
  return showAppSheet(context, _AnniversarySheet(anniversary: anniversary));
}

class _AnniversarySheet extends StatefulWidget {
  const _AnniversarySheet({this.anniversary});

  final Anniversary? anniversary;

  @override
  State<_AnniversarySheet> createState() => _AnniversarySheetState();
}

class _AnniversarySheetState extends State<_AnniversarySheet> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late DateTime _date;
  late bool _yearly;
  late int _colorIndex;

  bool get _isEdit => widget.anniversary != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.anniversary?.title ?? '');
    _note = TextEditingController(text: widget.anniversary?.note ?? '');
    _date = widget.anniversary?.date ?? dateOnly(DateTime.now());
    _yearly = widget.anniversary?.yearly ?? true;
    _colorIndex = widget.anniversary?.colorIndex ?? 0;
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
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showToast(context, '先给这个日子起个名字');
      return;
    }
    final store = AppScope.read(context);
    final item = Anniversary(
      id: widget.anniversary?.id ?? newId('anniv'),
      title: title,
      date: _date,
      note: _note.text.trim(),
      yearly: _yearly,
      colorIndex: _colorIndex,
    );
    if (_isEdit) {
      store.updateAnniversary(item);
    } else {
      store.addAnniversary(item);
    }
    showToast(context, _isEdit ? '已经改好了' : '这一天被好好记住了');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: _isEdit ? '编辑纪念日' : '添加纪念日',
      subtitle: '重要的日子，值得被单独记住。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FieldBox(
            child: TextField(
              controller: _title,
              style: const TextStyle(fontSize: 14, color: AppColors.ink),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('比如：来到这座城市'),
                hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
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
                    '日期',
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
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                '每年重复',
                style: TextStyle(fontSize: 13.5, color: AppColors.ink),
              ),
              const SizedBox(width: 8),
              const Text('到那天会显示「就是今天」', style: AppText.tiny),
              const Spacer(),
              Switch(
                value: _yearly,
                onChanged: (value) => setState(() => _yearly = value),
                activeTrackColor: AppColors.ink,
                activeThumbColor: AppColors.paper,
                inactiveTrackColor: AppColors.line2,
                inactiveThumbColor: AppColors.gray,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('颜色', style: AppText.group),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < accentPalette.length; i++) ...[
                Pressable(
                  onTap: () => setState(() => _colorIndex = i),
                  scale: .9,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: accentPalette[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _colorIndex == i
                            ? AppColors.ink
                            : Colors.transparent,
                        width: 1.6,
                      ),
                    ),
                    child: _colorIndex == i
                        ? const Center(
                            child: HandIcon(
                              'check',
                              size: 13,
                              color: AppColors.ink,
                            ),
                          )
                        : null,
                  ),
                ),
                if (i != accentPalette.length - 1) const SizedBox(width: 9),
              ],
            ],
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
                hintText: L10n.instance.t('那一天发生了什么？'),
                hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (_isEdit) ...[
                SizedBox(
                  width: 96,
                  child: OutlinePillButton(
                    label: '删除',
                    icon: 'trash',
                    height: 44,
                    onTap: () async {
                      final confirmed = await showConfirm(
                        context,
                        title: '删掉这个纪念日？',
                        message: '「${widget.anniversary!.title}」会被移除。',
                        confirmLabel: '删掉',
                      );
                      if (!confirmed || !context.mounted) return;
                      AppScope.read(
                        context,
                      ).deleteAnniversary(widget.anniversary!.id);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: InkPillButton(
                  label: '保存',
                  icon: 'check',
                  height: 44,
                  onTap: _save,
                ),
              ),
            ],
          ),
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
