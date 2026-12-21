import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';

import '../routes.dart';
import '../theme.dart';
import '../widgets/art_title.dart';
import '../widgets/common.dart';

class ExploreHome extends StatelessWidget {
  const ExploreHome({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 24,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Entrance(child: _ExploreHeader()),
                    const SizedBox(height: 10),
                    const Squiggle(),
                    const SizedBox(height: 18),
                    Entrance(
                      index: 1,
                      child: _ExploreGroup(
                        entries: [
                          _ExploreEntry(
                            icon: 'node',
                            kicker: '记下来',
                            title: '人生节点',
                            subtitle: '记录人生大小事',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.nodes),
                          ),
                          _ExploreEntry(
                            icon: 'planet',
                            kicker: '走远点',
                            title: '我的足迹',
                            subtitle: '点亮到过的地方',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.footprints),
                          ),
                          _ExploreEntry(
                            icon: 'bulb',
                            kicker: '想一想',
                            title: '创意栏目',
                            subtitle: '今天干什么？',
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.ideas),
                          ),
                          _ExploreEntry(
                            icon: 'note',
                            kicker: '写一句',
                            title: '随手记',
                            subtitle: '今天想到什么？',
                            onTap: () =>
                                Navigator.of(context).pushNamed(AppRoutes.note),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Entrance(
                      index: 2,
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: WaveLine(height: 30),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 8, bottom: 4),
                            child: Text(
                              '好奇心不用被安排，走到哪儿算哪儿。',
                              textAlign: TextAlign.center,
                              style: AppText.tiny,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ExploreHeader extends StatelessWidget {
  const _ExploreHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArtTitle('探索', english: 'Explore'),
            SizedBox(height: 6),
            Text('去发现生活里还没走过的小路', style: AppText.sub),
          ],
        ),
        Positioned(
          right: 6,
          top: 2,
          child: Transform.rotate(
            angle: .12,
            child: const HandIcon('star', size: 24),
          ),
        ),
        Positioned(
          right: 38,
          top: 27,
          child: Transform.rotate(
            angle: -.15,
            child: const HandIcon('star', size: 11, color: Color(0xFFC0B79E)),
          ),
        ),
      ],
    );
  }
}

class _ExploreEntry {
  const _ExploreEntry({
    required this.icon,
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final String kicker;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _ExploreGroup extends StatelessWidget {
  const _ExploreGroup({required this.entries});

  final List<_ExploreEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          Pressable(
            onTap: entries[i].onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  HandIcon(entries[i].icon, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entries[i].kicker, style: AppText.kicker),
                        const SizedBox(height: 1),
                        Text(entries[i].title, style: AppText.rowTitle),
                        const SizedBox(height: 1),
                        Text(entries[i].subtitle, style: AppText.sub),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const RoundArrow(size: 28),
                ],
              ),
            ),
          ),
          if (i != entries.length - 1) const Hairline(),
        ],
      ],
    );
  }
}
