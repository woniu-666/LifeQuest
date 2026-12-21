import 'dart:math';

import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';

import '../app_scope.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../routes.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/quote_card.dart';

const List<String> _ideaCategories = ['全部', '在家', '出门', '动动手', '一个人', '两个人'];
const int _pageSize = 20;

class IdeasScreen extends StatefulWidget {
  const IdeasScreen({super.key});

  @override
  State<IdeasScreen> createState() => _IdeasScreenState();
}

class _IdeasScreenState extends State<IdeasScreen> {
  final GlobalKey<QuoteCardState> _quoteKey = GlobalKey<QuoteCardState>();
  final ScrollController _scroll = ScrollController();

  String _category = '全部';
  int _visible = _pageSize;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter > 220) return;
    if (_visible >= _filtered.length) return;
    setState(() => _visible += _pageSize);
  }

  List<Idea> get _filtered => _category == '全部'
      ? seedIdeas
      : seedIdeas.where((idea) => idea.category == _category).toList();

  int _countFor(String category) => category == '全部'
      ? seedIdeas.length
      : seedIdeas.where((idea) => idea.category == category).length;

  void _selectCategory(String category) {
    if (_category == category) return;
    setState(() {
      _category = category;
      _visible = _pageSize;
    });
  }

  Future<void> _refresh() async {
    setState(() => _visible = _pageSize);
    await _quoteKey.currentState?.refresh();
  }

  Future<void> _openIdea(Idea idea) async {
    final result = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.idea, arguments: idea);
    if (!mounted || result is! String) return;
    final store = AppScope.read(context);
    store.addEvent(
      NodeEvent(
        id: newId('node'),
        date: DateTime.now(),
        title: '做了：$result',
        colorIndex: 4,
      ),
    );
    showToast(context, '已经把「$result」记进人生节点');
  }

  void _randomIdea() {
    final ideas = _filtered;
    if (ideas.isEmpty) return;
    _openIdea(ideas[Random().nextInt(ideas.length)]);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final ideas = _filtered;
    final shown = ideas.take(_visible).toList();

    return PageScaffold(
      title: '创意栏目',
      bottomSafe: true,
      child: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.ink,
            backgroundColor: AppColors.paper,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          '无聊不是坏事，它是灵感的入口。\n一百件小事，随便挑一件，做不做完都没关系。',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.gray,
                            height: 1.8,
                            letterSpacing: .2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (store.dailyReminder) ...[
                          QuoteCard(key: _quoteKey),
                          const SizedBox(height: 14),
                        ],
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (
                                var i = 0;
                                i < _ideaCategories.length;
                                i++
                              ) ...[
                                _IdeaChip(
                                  label: _ideaCategories[i],
                                  count: _countFor(_ideaCategories[i]),
                                  selected: _category == _ideaCategories[i],
                                  onTap: () =>
                                      _selectCategory(_ideaCategories[i]),
                                ),
                                if (i != _ideaCategories.length - 1)
                                  const SizedBox(width: 7),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SectionLabel(
                          '一百件小事',
                          trailing: Text(
                            '${shown.length} / ${ideas.length} 件',
                            style: AppText.tiny,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          _IdeaRow(
                            index: ideas.indexOf(shown[index]),
                            idea: shown[index],
                            onTap: () => _openIdea(shown[index]),
                          ),
                          if (index != shown.length - 1) const Hairline(),
                        ],
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: ideas.length > _visible
                        ? OutlinePillButton(
                            label:
                                '再看 ${min(_pageSize, ideas.length - _visible)} 件（还剩 ${ideas.length - _visible} 件）',
                            icon: 'chevd',
                            height: 40,
                            onTap: () => setState(() => _visible += _pageSize),
                          )
                        : Text(
                            '这一类已经全部看完啦。',
                            textAlign: TextAlign.center,
                            style: AppText.tiny,
                          ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: InkPillButton(
              label: '随机选一件',
              icon: 'question',
              onTap: _randomIdea,
            ),
          ),
        ],
      ),
    );
  }
}

class _IdeaChip extends StatelessWidget {
  const _IdeaChip({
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
    return Pressable(
      onTap: onTap,
      scale: .94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.ink : AppColors.line2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: selected ? AppColors.paper : AppColors.ink2,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 8.5,
                color: selected
                    ? AppColors.paper.withValues(alpha: .6)
                    : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdeaRow extends StatelessWidget {
  const _IdeaRow({
    required this.index,
    required this.idea,
    required this.onTap,
  });

  final int index;
  final Idea idea;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${index + 1}'.padLeft(2, '0'),
                style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idea.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text('${idea.category} · ${idea.meta}', style: AppText.tiny),
                ],
              ),
            ),
            const HandIcon('chev', size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
