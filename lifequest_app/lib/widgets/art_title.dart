import 'package:flutter/material.dart' hide Text;

import '../l10n/app_l10n.dart';
import '../l10n/app_language.dart';
import '../l10n/ui_text.dart';
import '../theme.dart';

/// 页面大标题：中文用圆润的卡通手写体，后面跟一个花体英文做装饰。
///
/// 英文只是装饰，所以不参与翻译；英文界面本身已经是英文，就不再重复。
class ArtTitle extends StatelessWidget {
  const ArtTitle(this.title, {super.key, this.english, this.size = 42});

  final String title;
  final String? english;
  final double size;

  @override
  Widget build(BuildContext context) {
    final language = L10n.instance.language;
    final showScript = english != null && language != AppLanguage.en;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(title, style: AppText.h1.copyWith(fontSize: size)),
        if (showScript) ...[
          const SizedBox(width: 8),
          Transform.translate(
            offset: Offset(0, -size * .08),
            child: Transform.rotate(
              angle: -.035,
              child: Text(
                english!,
                translate: false,
                style: TextStyle(
                  fontFamily: 'ScriptTitle',
                  fontSize: size * .64,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFD0955A),
                  height: 1,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
