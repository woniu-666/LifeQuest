import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_scope.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';
import 'achievement_wall.dart';
import 'anniversary_list.dart';

class LifeNodesScreen extends StatefulWidget {
  const LifeNodesScreen({super.key, this.initialSection = 0});

  /// 0 日历 · 1 成就墙 · 2 纪念日，预览时可直接指定。
  final int initialSection;

  @override
  State<LifeNodesScreen> createState() => _LifeNodesScreenState();
}

class _LifeNodesScreenState extends State<LifeNodesScreen> {
  int _mode = 0; // 0 年 · 1 月 · 2 周
  late int _section;
  late int _year;
  late int _month;
  late DateTime _weekStart;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection.clamp(0, 2);
    final today = dateOnly(DateTime.now());
    _year = today.year;
    _month = today.month;
    _weekStart = today.subtract(Duration(days: today.weekday - 1));
    _selectedDay = today;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final yearEvents = store.events
        .where((event) => event.date.year == _year)
        .toList();

    return PageScaffold(
      title: '人生节点',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '人生节点',
        onClear: () {
          AppScope.read(context).resetLifeNodes();
          showToast(context, '节点、成就和纪念日已清空');
        },
        onRestore: () {
          AppScope.read(context).resetLifeNodes(sample: true);
          showToast(context, '已恢复示例节点、成就和纪念日');
        },
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: Pressable(
                      onTap: () => setState(() => _section = i),
                      scale: .97,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _section == i
                              ? AppColors.ink
                              : Colors.white.withValues(alpha: .35),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _section == i
                                ? AppColors.ink
                                : AppColors.line2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            ['日历', '成就墙', '纪念日'][i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: _section == i
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: _section == i
                                  ? AppColors.paper
                                  : AppColors.ink2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i != 2) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: _section == 0
                ? _buildCalendarControls()
                : const SizedBox(width: double.infinity),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 340),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, .035),
                    end: Offset.zero,
                  ).animate(animation),
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: .992,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_bodyKey),
                child: _buildBody(store, yearEvents),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _bodyKey {
    if (_section != 0) return 'section-$_section';
    if (_mode == 0) return 'year-$_year';
    if (_mode == 1) return 'month-$_year-$_month';
    return 'week-${_weekStart.toIso8601String()}';
  }

  Widget _buildCalendarControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Pressable(
                  onTap: () => setState(() => _mode = i),
                  scale: .95,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 19),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mode == i ? AppColors.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: _mode == i ? AppColors.ink : AppColors.line2,
                      ),
                    ),
                    child: Text(
                      ['年', '月', '周'][i],
                      style: TextStyle(
                        fontSize: 12,
                        color: _mode == i ? AppColors.paper : AppColors.gray,
                        fontWeight: _mode == i
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                if (i != 2) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Pressable(
                onTap: () => _pickYear(context),
                child: Row(
                  children: [
                    Text(
                      '$_year 年',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        letterSpacing: .4,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const HandIcon('chevd', size: 15),
                  ],
                ),
              ),
              const Spacer(),
              SvgPicture.asset(
                'assets/illustrations/avatar_cat_0.svg',
                width: 34,
              ),
              const SizedBox(width: 2),
              SvgPicture.asset(
                'assets/illustrations/avatar_dog_4.svg',
                width: 34,
              ),
              const SizedBox(width: 4),
              const HandIcon('star', size: 15, color: AppColors.muted),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildBody(AppStore store, List<NodeEvent> yearEvents) {
    if (_section == 1) return const AchievementWall();
    if (_section == 2) return const AnniversaryList();
    if (_mode == 0) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          children: [
            _YearCalendar(
              year: _year,
              events: yearEvents,
              onMonthTap: (month) => setState(() {
                _month = month;
                _mode = 1;
              }),
              onDayTap: (date) => _openDay(context, date),
            ),
            const SizedBox(height: 14),
            _buildLegend(),
          ],
        ),
      );
    }
    if (_mode == 1) {
      final monthEvents =
          yearEvents.where((event) => event.date.month == _month).toList()
            ..sort((a, b) => a.date.compareTo(b.date));
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: _MonthView(
          year: _year,
          month: _month,
          events: monthEvents,
          onPrev: () => setState(() {
            if (_month == 1) {
              _month = 12;
              _year--;
            } else {
              _month--;
            }
          }),
          onNext: () => setState(() {
            if (_month == 12) {
              _month = 1;
              _year++;
            } else {
              _month++;
            }
          }),
          onDayTap: (date) => _openDay(context, date),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: _WeekView(
        weekStart: _weekStart,
        selectedDay: _selectedDay,
        events: store.events,
        onPrev: () => setState(
          () => _weekStart = _weekStart.subtract(const Duration(days: 7)),
        ),
        onNext: () => setState(
          () => _weekStart = _weekStart.add(const Duration(days: 7)),
        ),
        onSelect: (date) => setState(() => _selectedDay = date),
        onAdd: () => _openDay(context, _selectedDay),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final color in accentPalette.take(3))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        const SizedBox(width: 7),
        const Text('有记录的日子', style: AppText.tiny),
      ],
    );
  }

  Future<void> _pickYear(BuildContext context) async {
    final picked = await showAppSheet<int>(
      context,
      SheetShell(
        title: '选择年份',
        subtitle: '翻到哪一年，都可以。',
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var year = 2023; year <= 2032; year++)
              GestureDetector(
                onTap: () => Navigator.of(context).pop(year),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: _year == year ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _year == year ? AppColors.ink : AppColors.line2,
                    ),
                  ),
                  child: Text(
                    '$year',
                    style: TextStyle(
                      fontSize: 12,
                      color: _year == year ? AppColors.paper : AppColors.ink2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    setState(() => _year = picked);
  }

  Future<void> _openDay(BuildContext context, DateTime date) async {
    await showAppSheet(context, _DaySheet(date: date));
  }
}

class _YearCalendar extends StatelessWidget {
  const _YearCalendar({
    required this.year,
    required this.events,
    required this.onMonthTap,
    required this.onDayTap,
  });

  final int year;
  final List<NodeEvent> events;
  final ValueChanged<int> onMonthTap;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dotsByMonth = <int, Map<String, Color>>{};
    final countByMonth = <int, int>{};

    for (final event in events) {
      if (event.date.year != year) continue;
      final month = event.date.month;
      countByMonth[month] = (countByMonth[month] ?? 0) + 1;
      dotsByMonth.putIfAbsent(
            month,
            () => {},
          )['$year-$month-${event.date.day}'] ??=
          accentPalette[event.colorIndex % accentPalette.length];
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 660 ? 3 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var month = 1; month <= 12; month++)
              SizedBox(
                width: width,
                height: 190,
                child: _MonthBlock(
                  year: year,
                  month: month,
                  dotColors: dotsByMonth[month] ?? const {},
                  eventCount: countByMonth[month] ?? 0,
                  current: year == now.year && month == now.month,
                  onMonthTap: () => onMonthTap(month),
                  onDayTap: onDayTap,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MonthBlock extends StatelessWidget {
  const _MonthBlock({
    required this.year,
    required this.month,
    required this.dotColors,
    required this.eventCount,
    required this.current,
    required this.onMonthTap,
    required this.onDayTap,
  });

  final int year;
  final int month;
  final Map<String, Color> dotColors;
  final int eventCount;
  final bool current;
  final VoidCallback onMonthTap;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final offset = mondayOffset(year, month);
    final total = daysInMonth(year, month);
    final cells = <int?>[
      ...List<int?>.filled(offset, null),
      ...List<int?>.generate(total, (index) => index + 1),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Pressable(
      onTap: onMonthTap,
      scale: .98,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
        decoration: BoxDecoration(
          color: current
              ? AppColors.butter.withValues(alpha: .3)
              : Colors.white.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: current ? AppColors.ink : const Color(0xFFE1DACA),
            width: current ? 1.3 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$month',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: AppColors.ink,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 2, bottom: 2),
                  child: Text(
                    '月',
                    style: TextStyle(fontSize: 10, color: AppColors.gray),
                  ),
                ),
                const Spacer(),
                if (eventCount > 0)
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: dotColors.values.first,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text('$eventCount 件', style: AppText.tiny),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                for (final w in const ['一', '二', '三', '四', '五', '六', '日'])
                  Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Color(0xFFB7B1A2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var row = 0; row < cells.length ~/ 7; row++)
                    SizedBox(
                      height: 18,
                      child: Row(
                        children: [
                          for (var col = 0; col < 7; col++)
                            Expanded(
                              child: _MiniDay(
                                year: year,
                                month: month,
                                day: cells[row * 7 + col],
                                dotColors: dotColors,
                                onTap: onDayTap,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniDay extends StatelessWidget {
  const _MiniDay({
    required this.year,
    required this.month,
    required this.day,
    required this.dotColors,
    required this.onTap,
  });

  final int year;
  final int month;
  final int? day;
  final Map<String, Color> dotColors;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    if (day == null) return const SizedBox.shrink();
    final date = DateTime(year, month, day!);
    final dot = dotColors['$year-$month-$day'];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(date),
      child: Center(
        child: Container(
          width: 18,
          height: 18,
          decoration: dot == null
              ? null
              : BoxDecoration(
                  color: dot.withValues(alpha: .22),
                  shape: BoxShape.circle,
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 8.8,
                  color: AppColors.ink,
                  height: 1,
                  fontWeight: dot == null ? FontWeight.w400 : FontWeight.w700,
                ),
              ),
              Container(
                width: 3.2,
                height: 3.2,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  color: dot ?? Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.year,
    required this.month,
    required this.events,
    required this.onPrev,
    required this.onNext,
    required this.onDayTap,
  });

  final int year;
  final int month;
  final List<NodeEvent> events;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final offset = mondayOffset(year, month);
    final total = daysInMonth(year, month);
    final cells = <int?>[
      ...List<int?>.filled(offset, null),
      ...List<int?>.generate(total, (index) => index + 1),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final today = dateOnly(DateTime.now());
    final dots = <String, Color>{};
    for (final event in events) {
      dots.putIfAbsent(
        '${event.date.year}-${event.date.month}-${event.date.day}',
        () => accentPalette[event.colorIndex % accentPalette.length],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: onPrev,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HandIcon('back', size: 16),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$year 年 $month 月',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onNext,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HandIcon('chev', size: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final w in const ['一', '二', '三', '四', '五', '六', '日'])
                    Expanded(
                      child: Text(
                        w,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              for (var row = 0; row < cells.length ~/ 7; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: _BigDay(
                          date: cells[row * 7 + col] == null
                              ? null
                              : DateTime(year, month, cells[row * 7 + col]!),
                          today: today,
                          dot: cells[row * 7 + col] == null
                              ? null
                              : dots['$year-$month-${cells[row * 7 + col]}'],
                          onTap: onDayTap,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SectionLabel('这个月的小事'),
        const SizedBox(height: 6),
        if (events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 26),
            child: Text(
              '这个月还没有记录，空白也很好。',
              textAlign: TextAlign.center,
              style: AppText.tiny,
            ),
          )
        else
          for (final event in events.take(6))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color:
                          accentPalette[event.colorIndex %
                              accentPalette.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    fmtMonthDay(event.date),
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ink2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _BigDay extends StatelessWidget {
  const _BigDay({
    required this.date,
    required this.today,
    required this.dot,
    required this.onTap,
  });

  final DateTime? date;
  final DateTime today;
  final Color? dot;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    if (date == null) return const SizedBox(height: 43);
    final isToday = sameDay(date!, today);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(date!),
      child: SizedBox(
        height: 43,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isToday
                    ? Border.all(color: AppColors.ink, width: 1.1)
                    : null,
              ),
              child: Center(
                child: Text(
                  '${date!.day}',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.ink,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: dot ?? Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({
    required this.weekStart,
    required this.selectedDay,
    required this.events,
    required this.onPrev,
    required this.onNext,
    required this.onSelect,
    required this.onAdd,
  });

  final DateTime weekStart;
  final DateTime selectedDay;
  final List<NodeEvent> events;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final dayEvents =
        events.where((event) => sameDay(event.date, selectedDay)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperCard(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: onPrev,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HandIcon('back', size: 16),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '${fmtMonthDay(weekStart)} — ${fmtMonthDay(weekStart.add(const Duration(days: 6)))}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onNext,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HandIcon('chev', size: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: _WeekDay(
                        date: weekStart.add(Duration(days: i)),
                        selected: sameDay(
                          weekStart.add(Duration(days: i)),
                          selectedDay,
                        ),
                        hasEvent: events.any(
                          (event) => sameDay(
                            event.date,
                            weekStart.add(Duration(days: i)),
                          ),
                        ),
                        onTap: () => onSelect(weekStart.add(Duration(days: i))),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              '${selectedDay.month} 月 ${selectedDay.day} 日 · 周${weekdayCn(selectedDay.weekday)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onAdd,
              child: const Row(
                children: [
                  HandIcon('plus', size: 13),
                  SizedBox(width: 3),
                  Text(
                    '记一件',
                    style: TextStyle(fontSize: 10, color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        PaperCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: dayEvents.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 26),
                  child: Text(
                    '这一天还没有记录。\n不写也没关系。',
                    textAlign: TextAlign.center,
                    style: AppText.small,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < dayEvents.length; i++) ...[
                      _EventRow(event: dayEvents[i]),
                      if (i != dayEvents.length - 1) const Hairline(),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.date,
    required this.selected,
    required this.hasEvent,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool hasEvent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Text(
            weekdayCn(date.weekday),
            style: const TextStyle(fontSize: 8.5, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: selected ? AppColors.ink : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? AppColors.paper : AppColors.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: hasEvent ? accentPalette[1] : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final NodeEvent event;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: accentPalette[event.colorIndex % accentPalette.length],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              event.title,
              style: const TextStyle(fontSize: 12, color: AppColors.ink2),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final events = store.eventsOn(date);

    return SheetShell(
      title: '${date.month} 月 ${date.day} 日 · 周${weekdayCn(date.weekday)}',
      subtitle: '不写也没关系，想起来再补。',
      child: Column(
        children: [
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('这一天还没有小小的记录。', style: AppText.small),
            )
          else
            for (final event in events) ...[
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color:
                          accentPalette[event.colorIndex %
                              accentPalette.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.ink2,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => store.deleteEvent(event.id),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HandIcon('x', size: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              const Hairline(),
            ],
          const SizedBox(height: 14),
          InkPillButton(
            label: '记一件小事',
            icon: 'plus',
            onTap: () => showAppSheet(context, _EventEditorSheet(date: date)),
          ),
        ],
      ),
    );
  }
}

class _EventEditorSheet extends StatefulWidget {
  const _EventEditorSheet({required this.date});

  final DateTime date;

  @override
  State<_EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<_EventEditorSheet> {
  final TextEditingController _title = TextEditingController();
  int _color = 0;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: '记一件小事',
      subtitle:
          '${widget.date.year} 年 ${widget.date.month} 月 ${widget.date.day} 日',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: TextField(
              controller: _title,
              autofocus: true,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: L10n.instance.t('今天发生了什么？'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('选一个颜色', style: AppText.group),
          const SizedBox(height: 9),
          Row(
            children: [
              for (var i = 0; i < accentPalette.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(right: 9),
                    decoration: BoxDecoration(
                      color: accentPalette[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == i ? AppColors.ink : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          InkPillButton(
            label: '记下来',
            icon: 'check',
            onTap: () {
              final title = _title.text.trim();
              if (title.isEmpty) {
                showToast(context, '写一句就好');
                return;
              }
              AppScope.read(context).addEvent(
                NodeEvent(
                  id: newId('node'),
                  date: widget.date,
                  title: title,
                  colorIndex: _color,
                ),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
