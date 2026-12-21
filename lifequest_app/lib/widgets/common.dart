import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import '../l10n/app_l10n.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme.dart';

Route<T> softRoute<T>(Widget page, {RouteSettings? settings}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .028),
            end: Offset.zero,
          ).animate(curve),
          child: ScaleTransition(
            scale: Tween<double>(begin: .988, end: 1).animate(curve),
            child: child,
          ),
        ),
      );
    },
  );
}

class HandIcon extends StatelessWidget {
  const HandIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color = AppColors.ink,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

class Squiggle extends StatelessWidget {
  const Squiggle({super.key, this.height = 10});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: SvgPicture.asset(
        'assets/illustrations/squiggle.svg',
        fit: BoxFit.fill,
      ),
    );
  }
}

class WaveLine extends StatelessWidget {
  const WaveLine({super.key, this.height = 30});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: SvgPicture.asset(
        'assets/illustrations/wave_line.svg',
        fit: BoxFit.contain,
      ),
    );
  }
}

class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.color = const Color(0xCCFFFFFF),
    this.borderColor = AppColors.line,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );
  }
}

class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.circle = false,
    this.bordered = true,
    this.size = 16,
    this.color = AppColors.ink,
  });

  final String icon;
  final VoidCallback? onTap;
  final bool circle;
  final bool bordered;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        scale: .9,
        child: Container(
          width: circle ? 30 : 38,
          height: circle ? 30 : 28,
          decoration: BoxDecoration(
            border: bordered
                ? Border.all(color: AppColors.line2, width: 1.1)
                : null,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: HandIcon(icon, size: size, color: color),
          ),
        ),
      ),
    );
  }
}

class InkPillButton extends StatelessWidget {
  const InkPillButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 48,
    this.expand = true,
    this.textSize = 13,
  });

  final String label;
  final String? icon;
  final VoidCallback? onTap;
  final double height;
  final bool expand;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    final child = Opacity(
      opacity: onTap == null ? .45 : 1,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              HandIcon(icon!, size: 18, color: AppColors.paper),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: AppColors.paper,
                fontSize: textSize,
                fontWeight: FontWeight.w600,
                letterSpacing: .5,
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        scale: .97,
        child: expand ? SizedBox(width: double.infinity, child: child) : child,
      ),
    );
  }
}

class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.height = 44,
    this.expand = true,
  });

  final String label;
  final String? icon;
  final VoidCallback? onTap;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 1.2),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            HandIcon(icon!, size: 15),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: .3,
            ),
          ),
        ],
      ),
    );

    return Pressable(
      onTap: onTap,
      scale: .97,
      child: expand ? SizedBox(width: double.infinity, child: child) : child,
    );
  }
}

class RoundArrow extends StatelessWidget {
  const RoundArrow({super.key, this.onTap, this.size = 28});

  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.ink, width: 1.2),
        ),
        child: Center(child: HandIcon('chev', size: size * .5)),
      ),
    );
  }
}

class DishThumb extends StatelessWidget {
  const DishThumb({super.key, required this.art, this.size = 56});

  final String art;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * .92,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EADB),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE4DCC9)),
      ),
      child: SvgPicture.asset('assets/illustrations/dish_$art.svg'),
    );
  }
}

class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.kind,
    required this.index,
    this.size = 40,
    this.ring = false,
  });

  final String kind;
  final int index;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .04),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EFDF),
        shape: BoxShape.circle,
        border: Border.all(
          color: ring ? AppColors.ink : const Color(0xFFE2D8C2),
          width: ring ? 1.7 : 1,
        ),
      ),
      child: SvgPicture.asset('assets/illustrations/avatar_${kind}_$index.svg'),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text, style: AppText.group),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.text, {super.key, this.color = AppColors.gray});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line2),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: color, height: 1.2),
      ),
    );
  }
}

class DottedProgress extends StatelessWidget {
  const DottedProgress({
    super.key,
    required this.value,
    this.segments = 20,
    this.height = 4,
  });

  final double value;
  final int segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, animated, child) {
        final filled = (animated.clamp(0, 1) * segments).round();
        return Row(
          children: List.generate(segments, (index) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                height: height,
                margin: EdgeInsets.only(right: index == segments - 1 ? 0 : 4),
                decoration: BoxDecoration(
                  color: index < filled ? AppColors.ink : AppColors.line2,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class HandFab extends StatelessWidget {
  const HandFab({super.key, this.onTap, this.icon = 'plus'});

  final VoidCallback? onTap;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: .92,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.ink,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(child: HandIcon(icon, size: 23, color: AppColors.paper)),
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.color = AppColors.line, this.indent = 0});

  final Color color;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Container(height: 1, color: color),
    );
  }
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.showBack = true,
    this.bottomSafe = true,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBack;
  final bool bottomSafe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      resizeToAvoidBottomInset: true,
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        bottom: bottomSafe,
        child: Column(
          children: [
            _TopBar(title: title, showBack: showBack, actions: actions),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.showBack, this.actions});

  final String title;
  final bool showBack;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final resolvedActions =
        actions ??
        [
          SoftIconButton(icon: 'dots', onTap: () => showPageMenu(context)),
          const SizedBox(width: 7),
          SoftIconButton(
            icon: 'target',
            circle: true,
            onTap: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ];

    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          if (showBack)
            Positioned(
              left: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: SoftIconButton(
                  icon: 'back',
                  bordered: false,
                  onTap: () => Navigator.of(context).maybePop(),
                  size: 23,
                ),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 108),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'CartoonTitle',
                  fontSize: 19,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 0,
            bottom: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: resolvedActions,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showPageMenu(BuildContext context) async {
  await showAppSheet(
    context,
    SheetShell(
      title: '人生副本',
      subtitle: '慢慢来，今天只做一点点也没关系。',
      child: Column(
        children: [
          _MenuTile(
            icon: 'home',
            label: '回到首页',
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          const Hairline(),
          _MenuTile(
            icon: 'info',
            label: '关于人生副本',
            onTap: () {
              Navigator.of(context).pop();
              showAboutSheet(context);
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> showAboutSheet(BuildContext context) async {
  await showAppSheet(
    context,
    SheetShell(
      title: '关于',
      child: Column(
        children: [
          const PetAvatar(kind: 'cat', index: 0, size: 64),
          const SizedBox(height: 14),
          const Text(
            'LifeQuest · 人生副本',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '人生是自由书写的专属副本。\n不打卡，不催促，只把喜欢的生活留下来。',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
          const SizedBox(height: 18),
          const Text('v1.0.0 · 本地优先', style: AppText.tiny),
          const SizedBox(height: 22),
          InkPillButton(label: '知道啦', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    ),
  );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            HandIcon(icon, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.ink),
            ),
            const Spacer(),
            const HandIcon('chev', size: 14, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.paper,
    barrierColor: Colors.black.withValues(alpha: .22),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: child,
      );
    },
  );
}

class SheetShell extends StatelessWidget {
  const SheetShell({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.scrollable = false,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.line2,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: AppText.small),
        ],
        const SizedBox(height: 16),
        child,
        const SizedBox(height: 18),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
      child: scrollable ? SingleChildScrollView(child: content) : content,
    );
  }
}

Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '确定',
  String cancelLabel = '再想想',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      content: Text(message, style: AppText.body),
      actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            cancelLabel,
            style: const TextStyle(color: AppColors.gray),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            confirmLabel,
            style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

class SimpleField extends StatelessWidget {
  const SimpleField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 12.5, color: AppColors.ink, height: 1.6),
      decoration: InputDecoration(
        hintText: L10n.instance.t(hint),
        isDense: true,
        border: InputBorder.none,
        hintStyle: const TextStyle(color: AppColors.muted, fontSize: 12),
      ),
    );
  }
}

/// 轻轻上下漂浮的小装饰，用很慢的节奏，不抢注意力。
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 4,
    this.duration = const Duration(seconds: 5),
    this.rotation = .02,
    this.delay = Duration.zero,
  });

  final Widget child;
  final double amplitude;
  final Duration duration;
  final double rotation;
  final Duration delay;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.delay == Duration.zero) {
      _controller.repeat(reverse: true);
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, (t - .5) * 2 * widget.amplitude),
          child: Transform.rotate(
            angle: (t - .5) * widget.rotation * 2,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class DashedLine extends StatelessWidget {
  const DashedLine({
    super.key,
    this.color = AppColors.line2,
    this.dash = 4,
    this.gap = 3,
    this.strokeWidth = 1,
  });

  final Color color;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: strokeWidth,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(
          color: color,
          dash: dash,
          gap: gap,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({
    required this.color,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });

  final Color color;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}

/// 统一的按压缩放反馈，给所有可点区域一点轻轻的回应。
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.scale = .97,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDoubleTap;
  final double scale;
  final HitTestBehavior behavior;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  bool get _enabled =>
      widget.onTap != null ||
      widget.onLongPress != null ||
      widget.onDoubleTap != null;

  void _setDown(bool value) {
    if (!_enabled || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: (_) => _setDown(true),
      onTapUp: (_) => _setDown(false),
      onTapCancel: () => _setDown(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onDoubleTap: widget.onDoubleTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// 列表/区块入场：淡入 + 轻微上浮，按 index 依次出现。
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 60),
  });

  final Widget child;
  final int index;
  final Duration step;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, .055),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future<void>.delayed(widget.step * widget.index, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
