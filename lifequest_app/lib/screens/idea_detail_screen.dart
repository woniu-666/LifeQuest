import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';

import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class IdeaDetailScreen extends StatelessWidget {
  const IdeaDetailScreen({super.key, required this.idea});

  final Idea idea;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '一件小事',
      bottomSafe: true,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: .94, end: 1),
                    duration: const Duration(milliseconds: 460),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderSoft,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFDCD5EE)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppColors.paper,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: HandIcon('bulb', size: 30),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            idea.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              height: 1.6,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TagChip(idea.category),
                              const SizedBox(width: 8),
                              TagChip(idea.meta),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '做不做完都没关系，也不用告诉任何人。\n觉得有意思，就把它记进人生节点。',
                    textAlign: TextAlign.center,
                    style: AppText.small,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  child: OutlinePillButton(
                    label: '先放着',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkPillButton(
                    label: '记进人生节点',
                    icon: 'check',
                    height: 44,
                    onTap: () => Navigator.of(context).pop(idea.title),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
