import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';

import '../routes.dart';
import '../theme.dart';
import '../widgets/art_title.dart';
import '../widgets/common.dart';

class LifeHome extends StatelessWidget {
  const LifeHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          right: -8,
          top: 150,
          child: IgnorePointer(
            child: Floating(
              amplitude: 5,
              duration: Duration(seconds: 7),
              child: HandIcon('cloud', size: 58, color: Color(0x262A2620)),
            ),
          ),
        ),
        const Positioned(
          left: -10,
          top: 430,
          child: IgnorePointer(
            child: Floating(
              amplitude: 4,
              duration: Duration(seconds: 9),
              rotation: .03,
              child: HandIcon('cloud', size: 44, color: Color(0x1F2A2620)),
            ),
          ),
        ),
        const Positioned(
          right: 24,
          top: 320,
          child: IgnorePointer(
            child: Floating(
              amplitude: 3,
              duration: Duration(seconds: 5),
              delay: Duration(milliseconds: 900),
              child: HandIcon('sparkle', size: 14, color: Color(0x66C9A64B)),
            ),
          ),
        ),
        SafeArea(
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
                        const Entrance(child: _HomeHeader()),
                        const SizedBox(height: 10),
                        const Squiggle(),
                        const SizedBox(height: 14),
                        Entrance(
                          index: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _HomeSectionTitle('日常照料'),
                              const SizedBox(height: 4),
                              _EntryGroup(
                                entries: [
                                  _EntryData(
                                    icon: 'pot',
                                    kicker: '吃得好',
                                    title: '我的菜单',
                                    subtitle: '今天吃什么？',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.menu),
                                  ),
                                  _EntryData(
                                    icon: 'dumbbell',
                                    kicker: '动一动',
                                    title: '运动健身',
                                    subtitle: '今天运动了吗？',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.workout),
                                  ),
                                  _EntryData(
                                    icon: 'ledger',
                                    kicker: '算一算',
                                    title: '记账',
                                    subtitle: '记录日常收支',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.ledger),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Entrance(
                          index: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _HomeSectionTitle('出门准备'),
                              const SizedBox(height: 4),
                              _EntryGroup(
                                entries: [
                                  _EntryData(
                                    icon: 'case',
                                    kicker: '准备好',
                                    title: '行李清单',
                                    subtitle: '出门带什么？',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.packing),
                                  ),
                                  _EntryData(
                                    icon: 'shirt',
                                    kicker: '更合身',
                                    title: '衣物尺寸',
                                    subtitle: '今天穿什么？',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.closet),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Entrance(
                          index: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _HomeSectionTitle('生活记录'),
                              const SizedBox(height: 4),
                              _EntryGroup(
                                entries: [
                                  _EntryData(
                                    icon: 'paw',
                                    kicker: '陪着你',
                                    title: '宠物',
                                    subtitle: '记录宠物养护',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.pets),
                                  ),
                                  _EntryData(
                                    icon: 'clap',
                                    kicker: '看一看',
                                    title: '影视清单',
                                    subtitle: '今天看什么？',
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.movies),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const Entrance(
                          index: 4,
                          child: Padding(
                            padding: EdgeInsets.only(top: 20, bottom: 4),
                            child: Text(
                              '吃饭、运动、出门和记录，都是认真生活的一部分。',
                              textAlign: TextAlign.center,
                              style: AppText.tiny,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArtTitle('生活', english: 'Life'),
            SizedBox(height: 6),
            Text('按自己喜欢的方式去生活', style: AppText.sub),
          ],
        ),
        Positioned(
          right: 52,
          top: 2,
          child: Floating(
            amplitude: 3,
            duration: const Duration(seconds: 6),
            child: const HandIcon('sun', size: 24, color: Color(0xFFC9A64B)),
          ),
        ),
        Positioned(
          right: 8,
          top: 46,
          child: Floating(
            amplitude: 2,
            duration: const Duration(seconds: 4),
            delay: const Duration(milliseconds: 700),
            child: const HandIcon(
              'sparkle',
              size: 12,
              color: Color(0x99B7A26B),
            ),
          ),
        ),
        Positioned(right: 0, top: 2, child: HandIcon('home-f', size: 32)),
      ],
    );
  }
}

class _HomeSectionTitle extends StatelessWidget {
  const _HomeSectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const HandIcon('sparkle', size: 12, color: Color(0x99C9A64B)),
        const SizedBox(width: 6),
        Text(label, style: AppText.group),
        const SizedBox(width: 10),
        const Expanded(
          child: DashedLine(color: AppColors.line2, dash: 4, gap: 4),
        ),
      ],
    );
  }
}

class _EntryData {
  const _EntryData({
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

class _EntryGroup extends StatelessWidget {
  const _EntryGroup({required this.entries});

  final List<_EntryData> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          _EntryRow(data: entries[i]),
          if (i != entries.length - 1) const Hairline(),
        ],
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.data});

  final _EntryData data;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: data.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            HandIcon(data.icon, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.kicker, style: AppText.kicker),
                  const SizedBox(height: 1),
                  Text(data.title, style: AppText.rowTitle),
                  const SizedBox(height: 1),
                  Text(
                    data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sub,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: 1.2),
              ),
              child: const Center(child: HandIcon('chev', size: 14)),
            ),
          ],
        ),
      ),
    );
  }
}
