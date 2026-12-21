import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

Future<void> showDishEditor(BuildContext context, {Dish? dish}) {
  return showAppSheet(context, _DishEditorSheet(dish: dish));
}

class _DishEditorSheet extends StatefulWidget {
  const _DishEditorSheet({this.dish});

  final Dish? dish;

  @override
  State<_DishEditorSheet> createState() => _DishEditorSheetState();
}

class _DishEditorSheetState extends State<_DishEditorSheet> {
  static const _categories = ['荤菜', '素菜', '主食', '水果', '甜品'];
  static const _arts = [
    'fish',
    'veg',
    'noodle',
    'dump',
    'soup',
    'fruit',
    'chicken',
    'rice',
    'tea',
    'burger',
  ];

  late final TextEditingController _name;
  late final TextEditingController _store;
  late final TextEditingController _taste;
  late final TextEditingController _note;
  late String _category;
  late String _art;

  @override
  void initState() {
    super.initState();
    final dish = widget.dish;
    _name = TextEditingController(text: dish?.name ?? '');
    _store = TextEditingController(text: dish?.store ?? '');
    _taste = TextEditingController(text: dish?.taste ?? '');
    _note = TextEditingController(text: dish?.note ?? '');
    _category = dish?.category ?? '素菜';
    _art = dish?.art ?? 'veg';
  }

  @override
  void dispose() {
    _name.dispose();
    _store.dispose();
    _taste.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      showToast(context, '先给这道菜起个名字吧');
      return;
    }
    final store = AppScope.read(context);
    final dish = Dish(
      id: widget.dish?.id ?? newId('dish'),
      name: name,
      category: _category,
      art: _art,
      store: _store.text.trim(),
      taste: _taste.text.trim(),
      note: _note.text.trim(),
      saved: widget.dish?.saved ?? false,
      plannedToday: widget.dish?.plannedToday ?? false,
      plannedWeek: widget.dish?.plannedWeek ?? false,
    );
    if (widget.dish == null) {
      store.addDish(dish);
      showToast(context, '把「$name」放进菜单了');
    } else {
      store.updateDish(dish);
      showToast(context, '已经改好了');
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: widget.dish == null ? '添加菜品' : '编辑菜品',
      subtitle: '给这道菜留一句备注，之后会更容易想起它。',
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('菜名'),
          _FieldBox(
            child: TextField(
              controller: _name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('比如 红烧鱼'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _FieldLabel('分类'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in _categories)
                GestureDetector(
                  onTap: () => setState(() => _category = category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _category == category
                          ? AppColors.ink
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _category == category
                            ? AppColors.ink
                            : AppColors.line2,
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 11,
                        color: _category == category
                            ? AppColors.paper
                            : AppColors.ink2,
                        fontWeight: _category == category
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _FieldLabel('缩略插画'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final art in _arts)
                GestureDetector(
                  onTap: () => setState(() => _art = art),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _art == art ? AppColors.ink : Colors.transparent,
                        width: 1.4,
                      ),
                    ),
                    child: DishThumb(art: art, size: 46),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const _FieldLabel('常去店铺'),
          _FieldBox(
            child: TextField(
              controller: _store,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('家里 / 巷口小馆'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _FieldLabel('口味备注'),
          _FieldBox(
            child: TextField(
              controller: _taste,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('微辣 · 少油 · 多葱'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _FieldLabel('备注'),
          _FieldBox(
            child: TextField(
              controller: _note,
              maxLines: 3,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.ink,
                height: 1.6,
              ),
              decoration: InputDecoration.collapsed(
                hintText: L10n.instance.t('写一句关于这道菜的小事'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          InkPillButton(
            label: widget.dish == null ? '放进菜单' : '保存修改',
            icon: 'check',
            onTap: _save,
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(text, style: AppText.group),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}
