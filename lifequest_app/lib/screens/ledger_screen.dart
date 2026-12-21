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

class _Category {
  const _Category(this.name, this.icon, this.color);

  final String name;
  final String icon;
  final Color color;
}

const List<_Category> _categories = [
  _Category('餐饮', 'cup', Color(0xFFF1C9B3)),
  _Category('交通', 'bus', Color(0xFFBCD1E6)),
  _Category('购物', 'bag', Color(0xFFEFC5CC)),
  _Category('居家', 'home', Color(0xFFF3DFA9)),
  _Category('娱乐', 'clap', Color(0xFFCFC7E6)),
  _Category('医疗', 'med', Color(0xFFC6D8BB)),
  _Category('学习', 'book', Color(0xFFE7DBC3)),
  _Category('宠物', 'paw', Color(0xFFC6D8BB)),
  _Category('工资', 'ledger', Color(0xFFA9C79B)),
  _Category('其他', 'dots', Color(0xFFE7DBC3)),
];

_Category _categoryOf(String name) => _categories.firstWhere(
  (category) => category.name == name,
  orElse: () => _categories.last,
);

String _money(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${buffer.toString()}.${parts[1]}';
}

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  late DateTime _month;
  bool _stats = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final entries = store.ledgerInMonth(_month);
    final expense = entries
        .where((entry) => !entry.income)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    final income = entries
        .where((entry) => entry.income)
        .fold(0.0, (sum, entry) => sum + entry.amount);
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;

    return PageScaffold(
      title: '记账',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '记账',
        onClear: () {
          AppScope.read(context).resetLedger();
          showToast(context, '账目已清空');
        },
        onRestore: () {
          AppScope.read(context).resetLedger(sample: true);
          showToast(context, '已恢复示例账目');
        },
      ),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 104),
            children: [
              _MonthBar(
                month: _month,
                onPrev: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
                showBack: !isCurrent,
                onBack: () =>
                    setState(() => _month = DateTime(now.year, now.month)),
              ),
              const SizedBox(height: 10),
              _SummaryCard(
                expense: expense,
                income: income,
                count: entries.length,
              ),
              const SizedBox(height: 14),
              _Segmented(
                left: '明细',
                right: '统计',
                value: _stats ? 1 : 0,
                onChanged: (value) => setState(() => _stats = value == 1),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, .025),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _stats
                    ? _StatsView(
                        key: const ValueKey('stats'),
                        store: store,
                        month: _month,
                        entries: entries,
                      )
                    : _DetailView(
                        key: const ValueKey('detail'),
                        store: store,
                        entries: entries,
                        onTap: (entry) => _showEntry(context, store, entry),
                      ),
              ),
              const SizedBox(height: 18),
              Center(child: Text('记账是为了了解自己，不是为了苛责自己。', style: AppText.tiny)),
            ],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: InkPillButton(
              label: '记一笔',
              icon: 'plus',
              onTap: () => showAppSheet(context, const _EntrySheet()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEntry(
    BuildContext context,
    AppStore store,
    LedgerEntry entry,
  ) async {
    final category = _categoryOf(entry.category);
    await showAppSheet(
      context,
      SheetShell(
        title: entry.note.isEmpty ? entry.category : entry.note,
        subtitle:
            '${fmtDate(entry.date)} · ${entry.income ? '收入' : '支出'} · ${entry.category}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.line2),
                    ),
                    child: Center(child: HandIcon(category.icon, size: 18)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${entry.income ? '+' : '-'} ¥ ${_money(entry.amount)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinePillButton(
              label: '删掉这笔',
              icon: 'trash',
              onTap: () async {
                final confirmed = await showConfirm(
                  context,
                  title: '删掉这笔记录？',
                  message: '${entry.category} · ¥ ${_money(entry.amount)}',
                  confirmLabel: '删掉',
                );
                if (!confirmed || !context.mounted) return;
                store.deleteLedgerEntry(entry.id);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.month,
    required this.onPrev,
    required this.onNext,
    required this.showBack,
    required this.onBack,
  });

  final DateTime month;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final bool showBack;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Arrow(icon: 'back', onTap: onPrev),
        const SizedBox(width: 6),
        Text(
          '${month.year} 年 ${month.month} 月',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(width: 6),
        _Arrow(icon: 'chev', onTap: onNext),
        const Spacer(),
        if (showBack)
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.line2),
              ),
              child: const Text(
                '回到本月',
                style: TextStyle(fontSize: 9, color: AppColors.gray),
              ),
            ),
          ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.onTap});

  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: HandIcon(icon, size: 14, color: AppColors.gray),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.expense,
    required this.income,
    required this.count,
  });

  final double expense;
  final double income;
  final int count;

  @override
  Widget build(BuildContext context) {
    final balance = income - expense;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ink, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '本月支出',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: AppColors.gray,
                ),
              ),
              const Spacer(),
              Text('$count 笔', style: AppText.tiny),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 6, right: 5),
                child: Text(
                  '¥',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
                  ),
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: expense),
                duration: const Duration(milliseconds: 560),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Text(
                  _money(value),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.05,
                    letterSpacing: -.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Squiggle(height: 7),
          const SizedBox(height: 10),
          Row(
            children: [
              _MiniStat(label: '本月收入', value: '¥ ${_money(income)}'),
              Container(width: 1, height: 24, color: AppColors.line),
              _MiniStat(
                label: balance >= 0 ? '本月结余' : '本月透支',
                value: '¥ ${_money(balance.abs())}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.left,
    required this.right,
    required this.value,
    required this.onChanged,
  });

  final String left;
  final String right;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 2; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                height: 32,
                decoration: BoxDecoration(
                  color: value == i ? AppColors.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: value == i ? AppColors.ink : AppColors.line2,
                  ),
                ),
                child: Center(
                  child: Text(
                    i == 0 ? left : right,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: value == i
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: value == i ? AppColors.paper : AppColors.ink2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (i == 0) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({
    super.key,
    required this.store,
    required this.entries,
    required this.onTap,
  });

  final AppStore store;
  final List<LedgerEntry> entries;
  final ValueChanged<LedgerEntry> onTap;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            HandIcon('ledger', size: 34, color: AppColors.muted),
            SizedBox(height: 12),
            Text('这个月还没有记账', style: AppText.small),
            SizedBox(height: 4),
            Text('记下第一笔，从这里开始。', style: AppText.tiny),
          ],
        ),
      );
    }

    final spendByCategory = <String, double>{};
    for (final entry in entries.where((entry) => !entry.income)) {
      spendByCategory[entry.category] =
          (spendByCategory[entry.category] ?? 0) + entry.amount;
    }
    final used = _categories
        .where((category) => (spendByCategory[category.name] ?? 0) > 0)
        .toList();

    final groups = <DateTime, List<LedgerEntry>>{};
    for (final entry in entries) {
      final key = dateOnly(entry.date);
      groups.putIfAbsent(key, () => []).add(entry);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (used.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final category in used) ...[
                  _CategoryBubble(
                    category: category,
                    amount: spendByCategory[category.name] ?? 0,
                  ),
                  const SizedBox(width: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (final day in days) ...[
          _DayHeader(date: day, entries: groups[day]!),
          const SizedBox(height: 2),
          for (final entry in groups[day]!)
            _EntryRow(entry: entry, onTap: () => onTap(entry)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CategoryBubble extends StatelessWidget {
  const _CategoryBubble({required this.category, required this.amount});

  final _Category category;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: .45),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.line2),
            ),
            child: Center(child: HandIcon(category.icon, size: 19)),
          ),
          const SizedBox(height: 6),
          Text(
            category.name,
            style: const TextStyle(fontSize: 10.5, color: AppColors.ink2),
          ),
          const SizedBox(height: 2),
          Text(
            _money(amount),
            style: const TextStyle(fontSize: 9, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date, required this.entries});

  final DateTime date;
  final List<LedgerEntry> entries;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final label = sameDay(date, now)
        ? '今天'
        : sameDay(date, now.subtract(const Duration(days: 1)))
        ? '昨天'
        : '${date.month} 月 ${date.day} 日';
    final total = entries
        .where((entry) => !entry.income)
        .fold(0.0, (sum, entry) => sum + entry.amount);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '周${weekdayCn(date.weekday)}',
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          const Spacer(),
          if (total > 0)
            Text(
              '支出 ${_money(total)}',
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.onTap});

  final LedgerEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = _categoryOf(entry.category);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: .4),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(child: HandIcon(category.icon, size: 16)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.note.isEmpty ? entry.category : entry.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(entry.category, style: AppText.tiny),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${entry.income ? '+' : '-'}${_money(entry.amount)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: entry.income ? const Color(0xFF5B7A4E) : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView({
    super.key,
    required this.store,
    required this.month,
    required this.entries,
  });

  final AppStore store;
  final DateTime month;
  final List<LedgerEntry> entries;

  @override
  Widget build(BuildContext context) {
    final spend = <String, double>{};
    for (final entry in entries.where((entry) => !entry.income)) {
      spend[entry.category] = (spend[entry.category] ?? 0) + entry.amount;
    }
    final total = spend.values.fold(0.0, (sum, value) => sum + value);
    final ranking = spend.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final months = <DateTime>[];
    for (var i = 5; i >= 0; i--) {
      months.add(DateTime(month.year, month.month - i));
    }
    final monthly = <double>[];
    for (final item in months) {
      monthly.add(
        store
            .ledgerInMonth(item)
            .where((entry) => !entry.income)
            .fold(0.0, (sum, entry) => sum + entry.amount),
      );
    }
    final maxMonthly = monthly.isEmpty
        ? 0.0
        : monthly.reduce((a, b) => a > b ? a : b);

    if (total == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            HandIcon('question', size: 30, color: AppColors.muted),
            SizedBox(height: 12),
            Text('这个月还没有支出', style: AppText.small),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('支出分类'),
        const SizedBox(height: 10),
        for (final item in ranking) ...[
          _RankRow(
            category: _categoryOf(item.key),
            amount: item.value,
            ratio: item.value / total,
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        const SectionLabel('近六个月支出'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: SizedBox(
            height: 92,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < months.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          monthly[i] == 0 ? '' : _compact(monthly[i]),
                          style: const TextStyle(
                            fontSize: 7.5,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: maxMonthly == 0
                              ? 2
                              : 6 + (monthly[i] / maxMonthly) * 48,
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          decoration: BoxDecoration(
                            color: i == months.length - 1
                                ? AppColors.ink
                                : AppColors.tan,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                              bottom: Radius.circular(1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${months[i].month}月',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          '数字只是参考，花在自己喜欢的事情上也很好。',
          textAlign: TextAlign.center,
          style: AppText.tiny,
        ),
      ],
    );
  }

  String _compact(double value) {
    if (value >= 10000) return '${(value / 10000).toStringAsFixed(1)}w';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.category,
    required this.amount,
    required this.ratio,
  });

  final _Category category;
  final double amount;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: category.color.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(child: HandIcon(category.icon, size: 15)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.ink2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '¥ ${_money(amount)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Stack(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.02, 1),
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: category.color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet();

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  final TextEditingController _note = TextEditingController();

  bool _income = false;
  String _amount = '0';
  String _category = '餐饮';
  DateTime _date = dateOnly(DateTime.now());

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _key(String key) {
    setState(() {
      if (key == 'del') {
        _amount = _amount.length <= 1
            ? '0'
            : _amount.substring(0, _amount.length - 1);
      } else if (key == '.') {
        if (!_amount.contains('.')) _amount = '$_amount.';
      } else if (_amount == '0') {
        _amount = key;
      } else {
        final dot = _amount.indexOf('.');
        if (dot >= 0 && _amount.length - dot > 2) return;
        if (_amount.replaceAll('.', '').length >= 8) return;
        _amount += key;
      }
    });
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
    final value = double.tryParse(_amount) ?? 0;
    if (value <= 0) {
      showToast(context, '先输入一个金额吧');
      return;
    }
    final store = AppScope.read(context);
    store.addLedgerEntry(
      LedgerEntry(
        id: newId('ledger'),
        date: _date,
        amount: value,
        category: _category,
        income: _income,
        note: _note.text.trim(),
      ),
    );
    showToast(
      context,
      '已经记下 $_category ${_income ? '+' : '-'}¥ ${_money(value)}',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: '记一笔',
      subtitle: sameDay(_date, DateTime.now())
          ? '今天的花销，随手记一下。'
          : '记在 ${fmtDate(_date)} 这一天。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < 2; i++) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _income = i == 1;
                      _category = _income ? '工资' : '餐饮';
                    }),
                    child: Container(
                      height: 34,
                      decoration: BoxDecoration(
                        color: (_income ? 1 : 0) == i
                            ? AppColors.ink
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line2),
                      ),
                      child: Center(
                        child: Text(
                          i == 0 ? '支出' : '收入',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: (_income ? 1 : 0) == i
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: (_income ? 1 : 0) == i
                                ? AppColors.paper
                                : AppColors.ink2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (i == 0) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8, right: 6),
                child: Text(
                  '¥',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  _amount,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.05,
                    letterSpacing: -.5,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line2),
                  ),
                  child: Text(
                    sameDay(_date, DateTime.now()) ? '今天' : fmtMonthDay(_date),
                    style: const TextStyle(fontSize: 9, color: AppColors.gray),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Hairline(),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 32) / 5;
              final list = _income
                  ? [
                      _categories.firstWhere((item) => item.name == '工资'),
                      ..._categories.where(
                        (item) => item.name != '工资' && item.name != '餐饮',
                      ),
                      _categories.firstWhere((item) => item.name == '餐饮'),
                    ]
                  : _categories.where((item) => item.name != '工资').toList();
              return Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final category in list)
                    GestureDetector(
                      onTap: () => setState(() => _category = category.name),
                      child: SizedBox(
                        width: width,
                        child: Column(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _category == category.name
                                    ? AppColors.ink
                                    : category.color.withValues(alpha: .42),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _category == category.name
                                      ? AppColors.ink
                                      : AppColors.line2,
                                ),
                              ),
                              child: Center(
                                child: HandIcon(
                                  category.icon,
                                  size: 18,
                                  color: _category == category.name
                                      ? AppColors.paper
                                      : AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              category.name,
                              style: TextStyle(
                                fontSize: 9,
                                color: _category == category.name
                                    ? AppColors.ink
                                    : AppColors.gray,
                                fontWeight: _category == category.name
                                    ? FontWeight.w600
                                    : FontWeight.w400,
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
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            style: const TextStyle(fontSize: 11.5, color: AppColors.ink),
            decoration: InputDecoration.collapsed(
              hintText: L10n.instance.t('备注（选填）：买了什么'),
              hintStyle: TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 10),
          const Hairline(),
          const SizedBox(height: 10),
          _Keypad(onKey: _key),
          const SizedBox(height: 14),
          InkPillButton(label: '记下这笔', icon: 'check', onTap: _save),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', 'del'],
    ];
    return Column(
      children: [
        for (var row = 0; row < keys.length; row++) ...[
          Row(
            children: [
              for (var col = 0; col < keys[row].length; col++) ...[
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onKey(keys[row][col]),
                    child: Container(
                      height: 42,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: .75),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Center(
                        child: keys[row][col] == 'del'
                            ? const HandIcon(
                                'back',
                                size: 16,
                                color: AppColors.ink2,
                              )
                            : Text(
                                keys[row][col],
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                if (col != 2) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
