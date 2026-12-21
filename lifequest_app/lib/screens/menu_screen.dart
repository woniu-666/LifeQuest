import 'dart:math';

import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/reset_button.dart';
import 'dish_editor.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const _categories = ['全部', '荤菜', '素菜', '主食', '水果', '甜品'];

  final TextEditingController _search = TextEditingController();
  String _query = '';
  String _category = '全部';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int _countFor(String category) {
    final store = AppScope.read(context);
    if (category == '全部') return store.dishes.length;
    return store.dishes.where((dish) => dish.category == category).length;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final query = _query.trim();
    final lower = query.toLowerCase();
    bool hits(String value) =>
        value.contains(query) ||
        L10n.instance.t(value).toLowerCase().contains(lower);
    final dishes = store.dishes.where((dish) {
      final inCategory = _category == '全部' || dish.category == _category;
      final inQuery =
          query.isEmpty ||
          hits(dish.name) ||
          hits(dish.store) ||
          hits(dish.taste);
      return inCategory && inQuery;
    }).toList();

    return PageScaffold(
      title: '我的菜单',
      bottomSafe: true,
      actions: moduleTopActions(
        context,
        module: '我的菜单',
        onClear: () {
          AppScope.read(context).resetMenu();
          showToast(context, '菜单已清空');
        },
        onRestore: () {
          AppScope.read(context).resetMenu(sample: true);
          showToast(context, '已恢复示例菜单');
        },
      ),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 106),
            children: [
              _SearchRow(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                onAdd: () => showDishEditor(context),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _categories.length; i++) ...[
                      _CategoryTab(
                        label: _categories[i],
                        count: _countFor(_categories[i]),
                        selected: _category == _categories[i],
                        onTap: () => setState(() => _category = _categories[i]),
                      ),
                      if (i != _categories.length - 1)
                        const SizedBox(width: 16),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionLabel(
                '我的菜品',
                trailing: Text('${dishes.length} 道', style: AppText.tiny),
              ),
              const SizedBox(height: 2),
              if (dishes.isEmpty)
                _EmptyDishes(onAdd: () => showDishEditor(context))
              else
                for (var i = 0; i < dishes.length; i++) ...[
                  _DishRow(
                    dish: dishes[i],
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.dish, arguments: dishes[i].id),
                  ),
                  if (i != dishes.length - 1) const Hairline(),
                ],
              const SizedBox(height: 22),
              const Text(
                '长按菜品，可以安排进今日或本周菜单',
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
              label: '随机选一道',
              icon: 'question',
              onTap: dishes.isEmpty
                  ? null
                  : () => _showRandomDish(context, dishes),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showRandomDish(BuildContext context, List<Dish> dishes) async {
    final picked = await showDialog<Dish>(
      context: context,
      builder: (_) => _RandomDishDialog(dishes: dishes),
    );
    if (picked == null || !context.mounted) return;
    final store = AppScope.read(context);
    if (!picked.plannedToday) {
      store.toggleDishPlan(picked.id, today: true);
    }
    showToast(context, '今天吃「${picked.name}」，已经放进今日菜单');
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.onChanged,
    required this.onAdd,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.ink, width: 1.3),
              color: Colors.white.withValues(alpha: .35),
            ),
            child: Row(
              children: [
                const HandIcon('search', size: 16, color: AppColors.ink2),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.ink,
                    ),
                    decoration: InputDecoration.collapsed(
                      hintText: L10n.instance.t('搜索菜名'),
                      hintStyle: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Center(
              child: HandIcon('plus', size: 19, color: AppColors.paper),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? AppColors.ink : AppColors.gray,
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -3),
                child: Text(
                  '$count',
                  style: const TextStyle(fontSize: 8.5, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Container(
            width: 20,
            height: 2,
            color: selected ? AppColors.ink : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({required this.dish, required this.onTap});

  final Dish dish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final planned = dish.plannedToday || dish.plannedWeek;
    return Pressable(
      onTap: onTap,
      onLongPress: () {
        final store = AppScope.read(context);
        store.toggleDishPlan(dish.id, today: true);
        showToast(context, dish.plannedToday ? '已从今日菜单里拿掉' : '已经放进今天的菜单');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Hero(
              tag: 'dish-${dish.id}',
              child: DishThumb(art: dish.art),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.name, style: AppText.rowTitle),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(dish.category, style: AppText.tiny),
                      if (planned) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          dish.plannedToday ? '今日菜单' : '本周菜单',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const HandIcon('chev', size: 14, color: Color(0xFFB7B1A2)),
          ],
        ),
      ),
    );
  }
}

class _EmptyDishes extends StatelessWidget {
  const _EmptyDishes({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          const HandIcon('search', size: 30, color: AppColors.muted),
          const SizedBox(height: 12),
          const Text('没有找到这道菜', style: AppText.small),
          const SizedBox(height: 14),
          OutlinePillButton(label: '添加一道', expand: false, onTap: onAdd),
        ],
      ),
    );
  }
}

class _RandomDishDialog extends StatefulWidget {
  const _RandomDishDialog({required this.dishes});

  final List<Dish> dishes;

  @override
  State<_RandomDishDialog> createState() => _RandomDishDialogState();
}

class _RandomDishDialogState extends State<_RandomDishDialog> {
  late Dish _pick;

  @override
  void initState() {
    super.initState();
    _pick = widget.dishes[Random().nextInt(widget.dishes.length)];
  }

  void _reroll() {
    if (widget.dishes.length < 2) return;
    var next = _pick;
    while (next.id == _pick.id) {
      next = widget.dishes[Random().nextInt(widget.dishes.length)];
    }
    setState(() => _pick = next);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  '今天吃这个吧',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const HandIcon('x', size: 15, color: AppColors.gray),
                ),
              ],
            ),
            const SizedBox(height: 18),
            DishThumb(art: _pick.art, size: 108),
            const SizedBox(height: 16),
            Text(
              _pick.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${_pick.category}${_pick.taste.isEmpty ? '' : ' · ${_pick.taste}'}',
              style: AppText.small,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinePillButton(
                    label: '换一道',
                    icon: 'refresh',
                    onTap: _reroll,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkPillButton(
                    label: '就吃这个',
                    height: 44,
                    onTap: () => Navigator.of(context).pop(_pick),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
