import 'package:flutter/material.dart' hide Text;

import '../l10n/ui_text.dart';

import '../services/quote_service.dart';
import '../theme.dart';
import 'common.dart';

/// 网络三态 + 最近一次缓存：加载、失败重试、空内容兜底。
class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => QuoteCardState();
}

class QuoteCardState extends State<QuoteCard> {
  DailyQuote? _quote;
  bool _loading = true;
  bool _fromCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final cached = await QuoteService.readCache();
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _quote = cached;
        _fromCache = true;
        _loading = false;
      });
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final quote = await QuoteService.fetch();
      if (!mounted) return;
      setState(() {
        _quote = quote;
        _fromCache = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _fromCache = _quote != null;
        _error = _quote == null ? '网络有点慢，稍后再试' : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 13),
      decoration: BoxDecoration(
        color: AppColors.butter.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE7D9AE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HandIcon('bulb', size: 15),
              const SizedBox(width: 6),
              const Text(
                '今天的一句话',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink2,
                  letterSpacing: .6,
                ),
              ),
              const Spacer(),
              if (_fromCache)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Text('上次缓存', style: AppText.tiny),
                ),
              Pressable(
                onTap: _loading ? null : refresh,
                scale: .88,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: AnimatedRotation(
                    turns: _loading ? 1 : 0,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    child: HandIcon(
                      'refresh',
                      size: 14,
                      color: _loading ? AppColors.muted : AppColors.ink2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .04),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_quote != null) {
      return Column(
        key: ValueKey(_quote!.text),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _quote!.text,
            style: const TextStyle(
              fontSize: 13,
              height: 1.75,
              color: AppColors.ink,
              letterSpacing: .2,
            ),
          ),
          if (_quote!.from.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text('—— ${_quote!.from}', style: AppText.tiny),
          ],
          if (_error != null) ...[
            const SizedBox(height: 4),
            const Text(
              '网络没接上，先看上次那一句。',
              style: TextStyle(fontSize: 9, color: AppColors.muted),
            ),
          ],
        ],
      );
    }
    if (_loading) {
      return const Row(
        key: ValueKey('loading'),
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 1.6,
              color: AppColors.gray,
            ),
          ),
          SizedBox(width: 8),
          Text('正在捞一句话…', style: AppText.small),
        ],
      );
    }
    return Row(
      key: const ValueKey('error'),
      children: [
        Expanded(
          child: Text(
            _error ?? '这次没有捞到句子',
            style: const TextStyle(fontSize: 11, color: AppColors.gray),
          ),
        ),
        GestureDetector(
          onTap: refresh,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.line2),
            ),
            child: const Text(
              '再试一次',
              style: TextStyle(fontSize: 9.5, color: AppColors.ink2),
            ),
          ),
        ),
      ],
    );
  }
}
