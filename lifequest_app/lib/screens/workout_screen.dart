import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';

class _WorkoutType {
  const _WorkoutType(this.name, this.icon, this.color);

  final String name;
  final String icon;
  final Color color;
}

const List<_WorkoutType> _workoutTypes = [
  _WorkoutType('散步', 'walk', Color(0xFFC6D8BB)),
  _WorkoutType('跑步', 'run', Color(0xFFF1C9B3)),
  _WorkoutType('骑行', 'bike', Color(0xFFBCD1E6)),
  _WorkoutType('瑜伽', 'yoga', Color(0xFFCFC7E6)),
  _WorkoutType('拉伸', 'yoga', Color(0xFFF3DFA9)),
  _WorkoutType('力量', 'dumbbell', Color(0xFFE7DBC3)),
  _WorkoutType('游泳', 'swim', Color(0xFFBCD1E6)),
  _WorkoutType('其他', 'star', Color(0xFFEFC5CC)),
];

_WorkoutType _typeOf(String name) => _workoutTypes.firstWhere(
  (type) => type.name == name,
  orElse: () => _workoutTypes.last,
);

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final logs = store.workoutsSorted;
    final today = DateTime.now();
    final todayLogs = logs.where((log) => sameDay(log.date, today)).toList();
    final recent = logs.where((log) => !sameDay(log.date, today)).toList();

    return PageScaffold(
      title: '运动健身',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '运动健身',
        onClear: () {
          AppScope.read(context).resetWorkouts();
          showToast(context, '运动记录已清空');
        },
        onRestore: () {
          AppScope.read(context).resetWorkouts(sample: true);
          showToast(context, '已恢复示例运动数据');
        },
      ),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 104),
            children: [
              const Text(
                '不追求每天不断，动一动就好。\n身体会记得每一次舒服的伸展。',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.gray,
                  height: 1.8,
                  letterSpacing: .2,
                ),
              ),
              const SizedBox(height: 14),
              _WeekCard(
                logs: logs,
                count: store.weekWorkoutCount,
                minutes: store.weekWorkoutMinutes,
              ),
              const SizedBox(height: 16),
              SectionLabel(
                '今天',
                trailing: Text(
                  todayLogs.isEmpty ? '还没有记录' : '已记录 ${todayLogs.length} 次',
                  style: AppText.tiny,
                ),
              ),
              const SizedBox(height: 8),
              if (todayLogs.isEmpty)
                _TodayEmpty(onAdd: () => _openSheet(context))
              else
                for (final log in todayLogs) ...[
                  _WorkoutRow(
                    log: log,
                    onDelete: () => _delete(context, store, log),
                  ),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 16),
              SectionLabel(
                '最近的记录',
                trailing: Text('${recent.length} 次', style: AppText.tiny),
              ),
              const SizedBox(height: 4),
              if (recent.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    '还没有更多记录，等你想动的时候再开始。',
                    textAlign: TextAlign.center,
                    style: AppText.small,
                  ),
                )
              else
                for (var i = 0; i < recent.take(14).length; i++) ...[
                  _WorkoutRow(
                    log: recent[i],
                    showDate: true,
                    onDelete: () => _delete(context, store, recent[i]),
                  ),
                  if (i != recent.take(14).length - 1) const Hairline(),
                ],
              const SizedBox(height: 18),
              _StatRow(store: store),
              const SizedBox(height: 18),
              const Text(
                '每次记录都只属于你，不会有排行榜，也不会有提醒。',
                textAlign: TextAlign.center,
                style: AppText.tiny,
              ),
            ],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: InkPillButton(
              label: '记录一次运动',
              icon: 'plus',
              onTap: () => _openSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    await showAppSheet(context, const _WorkoutSheet());
  }

  Future<void> _delete(
    BuildContext context,
    AppStore store,
    WorkoutLog log,
  ) async {
    final confirmed = await showConfirm(
      context,
      title: '删掉这次记录？',
      message: '${_typeOf(log.type).name} · ${log.minutes} 分钟',
      confirmLabel: '删掉',
    );
    if (!confirmed || !context.mounted) return;
    store.deleteWorkout(log.id);
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.logs,
    required this.count,
    required this.minutes,
  });

  final List<WorkoutLog> logs;
  final int count;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = dateOnly(now);
    final monday = today.subtract(Duration(days: now.weekday - 1));

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.tan,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF2A2620), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '本周',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink2,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: AppColors.ink,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 3, bottom: 3),
                child: Text(
                  '次',
                  style: TextStyle(fontSize: 10, color: AppColors.ink2),
                ),
              ),
              const SizedBox(width: 10),
              Container(width: 1, height: 20, color: const Color(0x332A2620)),
              const SizedBox(width: 10),
              Text(
                '$minutes 分钟',
                style: const TextStyle(fontSize: 12, color: AppColors.ink2),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                Expanded(
                  child: _WeekDay(
                    label: weekdayCn(i + 1),
                    active: logs.any(
                      (log) => sameDay(log.date, monday.add(Duration(days: i))),
                    ),
                    isToday: sameDay(monday.add(Duration(days: i)), now),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.label,
    required this.active,
    required this.isToday,
  });

  final String label;
  final bool active;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isToday ? AppColors.ink : const Color(0xFF8B7F68),
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: active ? AppColors.ink : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: active
                  ? AppColors.ink
                  : isToday
                  ? AppColors.ink2
                  : const Color(0x552A2620),
              width: isToday && !active ? 1.4 : 1,
            ),
          ),
          child: active
              ? const Center(
                  child: HandIcon('check', size: 12, color: AppColors.paper),
                )
              : null,
        ),
      ],
    );
  }
}

class _TodayEmpty extends StatelessWidget {
  const _TodayEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.lavenderSoft,
              shape: BoxShape.circle,
            ),
            child: const Center(child: HandIcon('walk', size: 21)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今天还没有动',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 3),
                Text('想动的时候，哪怕十分钟也算。', style: AppText.tiny),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.ink, width: 1.1),
              ),
              child: const Text(
                '记一下',
                style: TextStyle(fontSize: 10, color: AppColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutRow extends StatelessWidget {
  const _WorkoutRow({
    required this.log,
    required this.onDelete,
    this.showDate = false,
  });

  final WorkoutLog log;
  final VoidCallback onDelete;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final type = _typeOf(log.type);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: type.color.withValues(alpha: .62),
              shape: BoxShape.circle,
            ),
            child: Center(child: HandIcon(type.icon, size: 19)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      log.type,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TagChip(log.feel),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  showDate
                      ? '${fmtMonthDay(log.date)} · ${log.note.isEmpty ? '没有写备注' : log.note}'
                      : (log.note.isEmpty ? '没有写备注' : log.note),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.tiny,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${log.minutes}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 2, right: 8),
            child: Text(
              '分钟',
              style: TextStyle(fontSize: 10, color: AppColors.gray),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: HandIcon('x', size: 11, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final log in store.workouts) {
      counts[log.type] = (counts[log.type] ?? 0) + 1;
    }
    var favorite = '—';
    var max = 0;
    counts.forEach((key, value) {
      if (value > max) {
        max = value;
        favorite = key;
      }
    });

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.line),
          bottom: BorderSide(color: AppColors.line),
        ),
      ),
      child: Row(
        children: [
          _Stat(label: '本月分钟', value: '${store.monthWorkoutMinutes}'),
          _Stat(label: '本周次数', value: '${store.weekWorkoutCount}'),
          _Stat(label: '最常做', value: favorite, small: true),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.small = false});

  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: small ? 13 : 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _WorkoutSheet extends StatefulWidget {
  const _WorkoutSheet();

  @override
  State<_WorkoutSheet> createState() => _WorkoutSheetState();
}

class _WorkoutSheetState extends State<_WorkoutSheet> {
  final TextEditingController _note = TextEditingController();

  String _type = '散步';
  int _minutes = 20;
  String _feel = '刚好';
  DateTime _date = dateOnly(DateTime.now());

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _save() {
    final store = AppScope.read(context);
    final log = WorkoutLog(
      id: newId('workout'),
      date: _date,
      type: _type,
      minutes: _minutes,
      feel: _feel,
      note: _note.text.trim(),
    );
    store.addWorkout(log);
    showToast(context, '已经记下 $_minutes 分钟的$_type');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: '记录一次运动',
      subtitle: '做了什么就记什么，不用凑满三十分钟。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('做了什么', style: AppText.group),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 24) / 4;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in _workoutTypes)
                    GestureDetector(
                      onTap: () => setState(() => _type = type.name),
                      child: Container(
                        width: width,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _type == type.name
                              ? AppColors.ink
                              : type.color.withValues(alpha: .34),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _type == type.name
                                ? AppColors.ink
                                : AppColors.line2,
                          ),
                        ),
                        child: Column(
                          children: [
                            HandIcon(
                              type.icon,
                              size: 18,
                              color: _type == type.name
                                  ? AppColors.paper
                                  : AppColors.ink,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              type.name,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: _type == type.name
                                    ? AppColors.paper
                                    : AppColors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('多久', style: AppText.group),
              const Spacer(),
              Text(
                '$_minutes 分钟',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minute in [10, 15, 20, 30, 45, 60, 90])
                _PickChip(
                  label: '$minute',
                  selected: _minutes == minute,
                  onTap: () => setState(() => _minutes = minute),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('感觉', style: AppText.group),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final feel in ['轻松', '刚好', '有点累'])
                _PickChip(
                  label: feel,
                  selected: _feel == feel,
                  onTap: () => setState(() => _feel = feel),
                ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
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
                    style: TextStyle(fontSize: 11.5, color: AppColors.ink),
                  ),
                  const Spacer(),
                  Text(
                    sameDay(_date, DateTime.now())
                        ? '今天'
                        : '${_date.year}.${two(_date.month)}.${two(_date.day)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: HandIcon('chev', size: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.ink,
              height: 1.6,
            ),
            decoration: InputDecoration.collapsed(
              hintText: L10n.instance.t('想写一句就写，比如「风很舒服」'),
              hintStyle: TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 18),
          InkPillButton(label: '记下来', icon: 'check', onTap: _save),
        ],
      ),
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.ink : AppColors.line2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? AppColors.paper : AppColors.ink2,
          ),
        ),
      ),
    );
  }
}
