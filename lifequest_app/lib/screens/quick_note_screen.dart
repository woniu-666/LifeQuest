import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../services/note_exporter.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';

class QuickNoteScreen extends StatefulWidget {
  const QuickNoteScreen({super.key});

  @override
  State<QuickNoteScreen> createState() => _QuickNoteScreenState();
}

class _QuickNoteScreenState extends State<QuickNoteScreen> {
  final GlobalKey _cardKey = GlobalKey();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  int _page = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final note = AppScope.read(context).noteBook;
      _controller.text = note.pages[_page];
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    AppScope.read(context).setNotePage(_page, value);
  }

  void _goNextPage() {
    final store = AppScope.read(context);
    store.setNotePage(_page, _controller.text);
    setState(() {
      _page = (_page + 1) % store.noteBook.pages.length;
      _controller.text = store.noteBook.pages[_page];
    });
    _focus.unfocus();
  }

  void _selectTemplate(int index) {
    AppScope.read(context).setNoteTemplate(index);
    setState(() {});
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) {
      if (mounted) showToast(context, '剪贴板里还没有文字');
      return;
    }
    final value = _controller.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final nextText = value.text.replaceRange(start, end, text);
    _controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + text.length),
    );
    _onChanged(nextText);
    _focus.requestFocus();
    if (mounted) showToast(context, '已经粘贴进来');
  }

  void _append() {
    final value = _controller.value;
    final needsBreak = value.text.isNotEmpty && !value.text.endsWith('\n');
    _controller.value = TextEditingValue(
      text: '${value.text}${needsBreak ? '\n' : ''}',
      selection: TextSelection.collapsed(
        offset: value.text.length + (needsBreak ? 1 : 0),
      ),
    );
    _onChanged(_controller.text);
    _focus.requestFocus();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    if (mounted) showToast(context, '文字已经复制');
  }

  Future<void> _clear() async {
    if (_controller.text.trim().isEmpty) return;
    final confirmed = await showConfirm(
      context,
      title: '清空这一页？',
      message: '这一页的文字会被清空，其他页不受影响。',
      confirmLabel: '清空',
    );
    if (!confirmed || !mounted) return;
    AppScope.read(context).clearNotePage(_page);
    setState(() => _controller.text = '');
    showToast(context, '这一页已经空出来了');
  }

  Future<void> _export() async {
    FocusScope.of(context).unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final path = await saveNoteImage(
        data.buffer.asUint8List(),
        'lifequest_note_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      if (path == null) {
        await Clipboard.setData(ClipboardData(text: _controller.text));
        if (!mounted) return;
        showToast(context, '网页版暂不能保存图片，已经把文字复制好了');
      } else {
        showToast(context, '高清卡片已经保存到 $path');
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: _controller.text));
      if (!mounted) return;
      showToast(context, '导出遇到一点问题，已经把文字复制好了');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final note = store.noteBook;
    final template = note.template;
    final style = _NoteStyle.of(template);
    final cardHeight = (MediaQuery.sizeOf(context).height * .56).clamp(
      380.0,
      540.0,
    );

    return PageScaffold(
      title: '随手记',
      bottomSafe: true,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  Expanded(
                    child: Pressable(
                      onTap: () => _selectTemplate(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        height: 34,
                        decoration: BoxDecoration(
                          color: template == i
                              ? AppColors.ink
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: template == i
                                ? AppColors.ink
                                : AppColors.line2,
                            width: 1.1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '模板${i + 1}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: template == i
                                  ? AppColors.paper
                                  : AppColors.ink2,
                              fontWeight: template == i
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i != 3) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                children: [
                  RepaintBoundary(
                    key: _cardKey,
                    child: Container(
                      width: double.infinity,
                      height: cardHeight,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: style.background,
                        borderRadius: BorderRadius.circular(style.radius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .06),
                            blurRadius: 26,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _NotePaperPainter(
                          template: template,
                          ink: style.ink,
                        ),
                        child: Padding(
                          padding: style.padding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '0${_page + 1}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.4,
                                      fontWeight: FontWeight.w600,
                                      color: style.pageColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'LIFEQUEST',
                                    style: TextStyle(
                                      fontSize: 7.5,
                                      letterSpacing: 1.6,
                                      color: style.pageColor.withValues(
                                        alpha: .8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  focusNode: _focus,
                                  onChanged: _onChanged,
                                  maxLines: null,
                                  expands: true,
                                  textAlignVertical: TextAlignVertical.top,
                                  cursorColor: style.ink,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: style.lineHeight,
                                    letterSpacing: .4,
                                    color: style.ink,
                                  ),
                                  decoration: style.hint.isEmpty
                                      ? null
                                      : InputDecoration.collapsed(
                                          hintText: style.hint,
                                          hintStyle: TextStyle(
                                            fontSize: 12,
                                            height: style.lineHeight,
                                            color: AppColors.muted.withValues(
                                              alpha: .8,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  SizedBox(
                    height: 28,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '${_page + 1} / ${note.pages.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.1,
                            color: AppColors.gray,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _goNextPage,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.ink,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '后移',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.paper,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDED8C8)),
              ),
              child: Row(
                children: [
                  _Action(icon: 'clip', label: '粘贴', onTap: _paste),
                  _Action(icon: 'plus', label: '追加', onTap: _append),
                  _Action(icon: 'copy', label: '复制', onTap: _copy),
                  _Action(
                    icon: 'pencil',
                    label: '编辑',
                    onTap: () => _focus.requestFocus(),
                  ),
                  _Action(icon: 'eraser', label: '清空', onTap: _clear),
                  _Action(
                    icon: 'download',
                    label: '导出高清',
                    black: true,
                    onTap: _export,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteStyle {
  const _NoteStyle({
    required this.background,
    required this.radius,
    required this.ink,
    required this.hint,
    required this.padding,
    required this.lineHeight,
    required this.pageColor,
  });

  final Color background;
  final double radius;
  final Color ink;
  final String hint;
  final EdgeInsets padding;
  final double lineHeight;
  final Color pageColor;

  static _NoteStyle of(int index) {
    switch (index) {
      case 1:
        return const _NoteStyle(
          background: Color(0xFFF3EFFA),
          radius: 8,
          ink: Color(0xFF2E2B24),
          hint: '在这里写一点今天的心情…',
          padding: EdgeInsets.fromLTRB(30, 50, 30, 26),
          lineHeight: 2.05,
          pageColor: Color(0xFF9A93AC),
        );
      case 2:
        return const _NoteStyle(
          background: Color(0xFFEEF3E9),
          radius: 8,
          ink: Color(0xFF2E3528),
          hint: '写一句就好，不用写完整。',
          padding: EdgeInsets.fromLTRB(44, 30, 28, 26),
          lineHeight: 1.95,
          pageColor: Color(0xFF8E9A85),
        );
      case 3:
        return const _NoteStyle(
          background: Color(0xFFF6EDDB),
          radius: 4,
          ink: Color(0xFF3A3327),
          hint: '把想记住的一件小事留在这里。',
          padding: EdgeInsets.fromLTRB(30, 96, 30, 26),
          lineHeight: 2,
          pageColor: Color(0xFFA99B7D),
        );
      default:
        return const _NoteStyle(
          background: Color(0xFFFFFEF9),
          radius: 5,
          ink: Color(0xFF2E2B24),
          hint: '写点什么吧…',
          padding: EdgeInsets.fromLTRB(30, 28, 30, 26),
          lineHeight: 2.05,
          pageColor: Color(0xFFB0A998),
        );
    }
  }
}

/// 四个模板的纸张装饰：双线框 / 和纸胶带 + 虚线框 / 格纹活页 / 明信片邮票。
class _NotePaperPainter extends CustomPainter {
  _NotePaperPainter({required this.template, required this.ink});

  final int template;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    switch (template) {
      case 1:
        _paintTape(canvas, size);
        break;
      case 2:
        _paintGrid(canvas, size);
        break;
      case 3:
        _paintPostcard(canvas, size);
        break;
      default:
        _paintDoubleFrame(canvas, size);
    }
  }

  void _paintDoubleFrame(Canvas canvas, Size size) {
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFE2DAC5);
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = const Color(0xFFD8CDB2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(.7, .7, size.width - 1.4, size.height - 1.4),
        const Radius.circular(5),
      ),
      outer,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(9, 9, size.width - 18, size.height - 18),
        const Radius.circular(3),
      ),
      inner,
    );

    final tick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFFC9BDA1);
    void corner(Offset point, double dx, double dy) {
      canvas.drawLine(point, point + Offset(7 * dx, 0), tick);
      canvas.drawLine(point, point + Offset(0, 7 * dy), tick);
    }

    corner(const Offset(9, 9), 1, 1);
    corner(Offset(size.width - 9, 9), -1, 1);
    corner(Offset(9, size.height - 9), 1, -1);
    corner(Offset(size.width - 9, size.height - 9), -1, -1);
  }

  void _paintTape(Canvas canvas, Size size) {
    final dashed = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = const Color(0xFFCFC6E2);
    _dashedRRect(
      canvas,
      RRect.fromRectAndRadius(
        Rect.fromLTWH(14, 14, size.width - 28, size.height - 28),
        const Radius.circular(6),
      ),
      dashed,
    );

    void tape(
      Offset center,
      double angle,
      double width,
      double height,
      Color color,
    ) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(rect, Paint()..color = color);
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = const Color(0x44FFFFFF),
      );
      canvas.restore();
    }

    tape(Offset(48, 12), -.07, 66, 21, const Color(0xB8F0DFAE));
    tape(Offset(size.width - 44, 11), .09, 58, 19, const Color(0xB0CFC7E6));
  }

  void _paintGrid(Canvas canvas, Size size) {
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = const Color(0x2EA9C79B);
    for (var x = 0.0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    canvas.drawLine(
      const Offset(34, 0),
      Offset(34, size.height),
      Paint()
        ..strokeWidth = .9
        ..color = const Color(0x55E3A6B1),
    );

    final holeBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFFB8C6AE);
    final holeFill = Paint()..color = const Color(0xFFF7FBF3);
    for (final ratio in [.24, .5, .76]) {
      final center = Offset(17, size.height * ratio);
      canvas.drawCircle(center, 4.2, holeFill);
      canvas.drawCircle(center, 4.2, holeBorder);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
        const Radius.circular(8),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFC6D8BB),
    );
  }

  void _paintPostcard(Canvas canvas, Size size) {
    final rule = Paint()
      ..strokeWidth = .8
      ..color = const Color(0x2EB9A98A);
    for (var y = 108.0; y < size.height - 20; y += 26) {
      canvas.drawLine(Offset(26, y), Offset(size.width - 26, y), rule);
    }

    final label = TextPainter(
      text: TextSpan(
        text: 'POST CARD',
        style: TextStyle(
          fontSize: 8,
          letterSpacing: 3.2,
          color: const Color(0x99705F41),
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, const Offset(30, 44));

    final stamp = Rect.fromLTWH(size.width - 84, 24, 48, 56);
    final stampBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x66A89A7C);
    _dashedRect(canvas, stamp, stampBorder, dash: 2.6, gap: 2.4);

    final motif = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0x77705F41)
      ..strokeCap = StrokeCap.round;
    final cx = stamp.center.dx;
    final by = stamp.bottom - 12;
    canvas.drawPath(
      Path()
        ..moveTo(cx - 13, by)
        ..lineTo(cx - 4, by - 17)
        ..lineTo(cx + 2, by - 7)
        ..lineTo(cx + 7, by - 14)
        ..lineTo(cx + 14, by),
      motif,
    );
    canvas.drawCircle(
      Offset(cx, stamp.top + 14),
      4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x77705F41),
    );

    final post = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x336E6453);
    final center = Offset(size.width - 52, size.height - 44);
    canvas.drawCircle(center, 19, post);
    canvas.drawCircle(center, 15, post..strokeWidth = .6);
    for (var i = 0; i < 3; i++) {
      final y = center.dy - 5 + i * 5.0;
      final path = Path()..moveTo(center.dx - 32, y);
      for (var x = -32.0; x < 2; x += 6) {
        path.relativeQuadraticBezierTo(3, -3, 6, 0);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = const Color(0x266E6453),
      );
    }
  }

  void _dashedRRect(Canvas canvas, RRect rrect, Paint paint) {
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 4.5), paint);
        distance += 4.5 + 3.5;
      }
    }
  }

  void _dashedRect(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    double dash = 4,
    double gap = 3,
  }) {
    void line(Offset a, Offset b) {
      final delta = b - a;
      final length = delta.distance;
      final direction = delta / length;
      var distance = 0.0;
      while (distance < length) {
        final end = (distance + dash).clamp(0, length).toDouble();
        canvas.drawLine(a + direction * distance, a + direction * end, paint);
        distance += dash + gap;
      }
    }

    line(rect.topLeft, rect.topRight);
    line(rect.topRight, rect.bottomRight);
    line(rect.bottomRight, rect.bottomLeft);
    line(rect.bottomLeft, rect.topLeft);
  }

  @override
  bool shouldRepaint(covariant _NotePaperPainter oldDelegate) =>
      oldDelegate.template != template || oldDelegate.ink != ink;
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.black = false,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool black;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: black ? 7 : 3),
          decoration: black
              ? BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(11),
                )
              : null,
          child: Column(
            children: [
              HandIcon(
                icon,
                size: 19,
                color: black ? AppColors.paper : AppColors.ink2,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: black ? AppColors.paper : AppColors.ink2,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
