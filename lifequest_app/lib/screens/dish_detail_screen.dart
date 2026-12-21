import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import 'dish_editor.dart';

class DishDetailScreen extends StatelessWidget {
  const DishDetailScreen({super.key, required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final matches = store.dishes.where((dish) => dish.id == dishId);
    if (matches.isEmpty) {
      return PageScaffold(
        title: '菜品详情',
        child: Center(child: Text('这道菜已经不在了', style: AppText.small)),
      );
    }
    final dish = matches.first;

    return PageScaffold(
      title: '菜品详情',
      bottomSafe: true,
      actions: [
        SoftIconButton(
          icon: 'pencil',
          onTap: () => showDishEditor(context, dish: dish),
        ),
        const SizedBox(width: 7),
        SoftIconButton(
          icon: 'target',
          circle: true,
          onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Hero(dish: dish),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: Text(dish.name, style: AppText.h3)),
                      TagChip(dish.category),
                      if (dish.taste.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            dish.taste,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.tiny,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dish.note.isEmpty ? '还没有写下关于这道菜的小事。' : dish.note,
                    style: AppText.body.copyWith(color: AppColors.gray),
                  ),
                  const SizedBox(height: 14),
                  PaperCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          label: '常去店铺',
                          value: dish.store.isEmpty ? '还没有记录' : dish.store,
                        ),
                        const Hairline(),
                        _InfoRow(
                          label: '口味备注',
                          value: dish.taste.isEmpty ? '还没有记录' : dish.taste,
                        ),
                        if (dish.plannedToday || dish.plannedWeek) ...[
                          const Hairline(),
                          _InfoRow(
                            label: '菜单安排',
                            value: [
                              if (dish.plannedToday) '今日菜单',
                              if (dish.plannedWeek) '本周菜单',
                            ].join(' · '),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SectionLabel('安排进菜单'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinePillButton(
                          label: dish.plannedToday ? '已加入今日菜单' : '加入今日菜单',
                          icon: dish.plannedToday ? 'check' : null,
                          onTap: () {
                            store.toggleDishPlan(dish.id, today: true);
                            showToast(
                              context,
                              dish.plannedToday
                                  ? '已从今日菜单里拿掉'
                                  : '今天吃「${dish.name}」',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinePillButton(
                          label: dish.plannedWeek ? '已安排到本周' : '安排到本周',
                          icon: dish.plannedWeek ? 'check' : null,
                          onTap: () {
                            store.toggleDishPlan(dish.id, today: false);
                            showToast(
                              context,
                              dish.plannedWeek ? '已从本周菜单里拿掉' : '已经安排进本周菜单',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('不用急着决定，菜单可以随时改。', style: AppText.tiny),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: InkPillButton(
              label: dish.saved ? '已记下这道菜' : '记下这道菜',
              icon: dish.saved ? 'check' : 'star',
              onTap: () {
                store.toggleDishSaved(dish.id);
                showToast(context, dish.saved ? '已经放进你的收藏' : '已从收藏里拿掉');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 208,
      decoration: BoxDecoration(
        color: const Color(0xFFF1E7D2),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE0D5BE)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.paper.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFDCD3BF)),
              ),
              child: Text(
                '${dish.category} · 家常',
                style: const TextStyle(fontSize: 10, color: AppColors.gray),
              ),
            ),
          ),
          Center(
            child: Hero(
              tag: 'dish-${dish.id}',
              child: SvgPicture.asset(
                'assets/illustrations/dish_${dish.art}.svg',
                width: 188,
                height: 188,
              ),
            ),
          ),
          const Positioned(
            right: 16,
            bottom: 14,
            child: HandIcon('star', size: 28, color: Color(0xFFB9AE8F)),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.gray),
          ),
          const Spacer(),
          const SizedBox(width: 20),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
