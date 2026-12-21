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

class PackingScreen extends StatefulWidget {
  const PackingScreen({super.key});

  @override
  State<PackingScreen> createState() => _PackingScreenState();
}

class _PackingScreenState extends State<PackingScreen> {
  final Set<String> _collapsed = {};
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final store = AppScope.read(context);
      _collapsed.addAll(store.packing.skip(1).map((group) => group.id));
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final done = store.packingDone;
    final total = store.packingTotal;
    final ratio = total == 0 ? 0.0 : done / total;

    return PageScaffold(
      title: '行李清单',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '行李清单',
        onClear: () {
          AppScope.read(context).resetPacking();
          showToast(context, '行李清单已清空');
        },
        onRestore: () {
          AppScope.read(context).resetPacking(sample: true);
          showToast(context, '已恢复示例行李清单');
        },
      ),
      floatingActionButton: HandFab(onTap: () => _showAddOptions(context)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('旅行清单', style: AppText.h2),
                const Spacer(),
                GestureDetector(
                  onTap: () => _reset(context, store),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.line2),
                    ),
                    child: const Text(
                      '重新收拾',
                      style: TextStyle(fontSize: 10, color: AppColors.gray),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text.rich(
              TextSpan(
                text: '已装 ',
                style: AppText.small.copyWith(fontSize: 10),
                children: [
                  TextSpan(
                    text: '$done',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: ' / $total',
                    style: const TextStyle(color: AppColors.gray),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            DottedProgress(value: ratio),
            const SizedBox(height: 10),
            if (store.packing.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: Text('还没有分组，先加一个吧', style: AppText.small)),
              )
            else
              for (final group in store.packing) ...[
                _GroupBlock(
                  group: group,
                  collapsed: _collapsed.contains(group.id),
                  onToggle: () => setState(() {
                    if (_collapsed.contains(group.id)) {
                      _collapsed.remove(group.id);
                    } else {
                      _collapsed.add(group.id);
                    }
                  }),
                  onToggleItem: (item) =>
                      store.togglePackingItem(group.id, item.id),
                  onDeleteItem: (item) {
                    store.deletePackingItem(group.id, item.id);
                    showToast(context, '已经拿掉「${item.name}」');
                  },
                ),
              ],
            const SizedBox(height: 16),
            const Text(
              '不用一次收拾完，想带什么就加什么。',
              textAlign: TextAlign.center,
              style: AppText.tiny,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reset(BuildContext context, AppStore store) async {
    if (store.packingTotal == 0) return;
    final confirmed = await showConfirm(
      context,
      title: '重新收拾一遍？',
      message: '所有勾选会回到未装状态，清单本身会保留。',
      confirmLabel: '重新开始',
    );
    if (!confirmed || !context.mounted) return;
    store.uncheckPacking();
    showToast(context, '好啦，从头慢慢收拾');
  }

  Future<void> _showAddOptions(BuildContext context) async {
    final choice = await showAppSheet<String>(
      context,
      SheetShell(
        title: '往清单里加点什么',
        subtitle: '一次加一样，不着急。',
        child: Column(
          children: [
            _AddOption(
              icon: 'check',
              title: '添加物品',
              subtitle: '放进已有的分组',
              onTap: () => Navigator.of(context).pop('item'),
            ),
            const SizedBox(height: 10),
            _AddOption(
              icon: 'case',
              title: '添加分组',
              subtitle: '比如 随身包、背包、化妆包',
              onTap: () => Navigator.of(context).pop('group'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'item') {
      await showAppSheet(
        context,
        _AddItemSheet(groups: AppScope.read(context).packing),
      );
    } else {
      await _showAddGroup(context);
    }
  }

  Future<void> _showAddGroup(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          '新的分组',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(hintText: L10n.instance.t('比如 随身包')),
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
              '添加',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    if (!context.mounted || name == null || name.isEmpty) return;
    AppScope.read(context).addPackingGroup(name);
    showToast(context, '新分组「$name」已经放好了');
  }
}

class _GroupBlock extends StatelessWidget {
  const _GroupBlock({
    required this.group,
    required this.collapsed,
    required this.onToggle,
    required this.onToggleItem,
    required this.onDeleteItem,
  });

  final PackingGroup group;
  final bool collapsed;
  final VoidCallback onToggle;
  final ValueChanged<PackingItem> onToggleItem;
  final ValueChanged<PackingItem> onDeleteItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  '${group.doneCount} / ${group.totalCount}',
                  style: const TextStyle(fontSize: 10, color: AppColors.gray),
                ),
                const SizedBox(width: 8),
                HandIcon(
                  collapsed ? 'chevd' : 'chevu',
                  size: 14,
                  color: AppColors.gray,
                ),
              ],
            ),
          ),
        ),
        if (!collapsed)
          for (final item in group.items) ...[
            _PackRow(
              item: item,
              onTap: () => onToggleItem(item),
              onDelete: () => onDeleteItem(item),
            ),
            const Hairline(),
          ]
        else
          const Hairline(),
      ],
    );
  }
}

class _PackRow extends StatelessWidget {
  const _PackRow({
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final PackingItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: item.done ? AppColors.ink : AppColors.paper,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.ink, width: 1.5),
              ),
              child: item.done
                  ? const Center(
                      child: HandIcon(
                        'check',
                        size: 12,
                        color: AppColors.paper,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  fontSize: 12,
                  color: item.done ? AppColors.muted : AppColors.ink,
                  decoration: item.done
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: AppColors.muted,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDelete,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: HandIcon('x', size: 12, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddOption extends StatelessWidget {
  const _AddOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.lavenderSoft,
                shape: BoxShape.circle,
              ),
              child: Center(child: HandIcon(icon, size: 20)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.tiny),
              ],
            ),
            const Spacer(),
            const HandIcon('chev', size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _AddItemSheet extends StatefulWidget {
  const _AddItemSheet({required this.groups});

  final List<PackingGroup> groups;

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final TextEditingController _name = TextEditingController();
  late String? _groupId;

  @override
  void initState() {
    super.initState();
    _groupId = widget.groups.isEmpty ? null : widget.groups.first.id;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: '添加物品',
      subtitle: '放进哪个分组都可以。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final group in widget.groups)
                GestureDetector(
                  onTap: () => setState(() => _groupId = group.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _groupId == group.id
                          ? AppColors.ink
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _groupId == group.id
                            ? AppColors.ink
                            : AppColors.line2,
                      ),
                    ),
                    child: Text(
                      group.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: _groupId == group.id
                            ? AppColors.paper
                            : AppColors.ink2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: TextField(
              controller: _name,
              autofocus: true,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: L10n.instance.t('物品名称，比如 充电宝'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          InkPillButton(
            label: '放进清单',
            icon: 'plus',
            onTap: () {
              final name = _name.text.trim();
              if (name.isEmpty || _groupId == null) {
                showToast(context, '先写下要带的东西吧');
                return;
              }
              AppScope.read(context).addPackingItem(_groupId!, name);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
