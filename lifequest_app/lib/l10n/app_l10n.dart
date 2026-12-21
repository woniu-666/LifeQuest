import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_language.dart';

/// 文案翻译器：以中文原文为 key，在运行时按语言查表。
///
/// 这样页面里所有 `Text('中文')` 都能自动跟随语言切换，不需要给每条文案起 key。
/// 带变量的句子用 [templates] 里的 `{}` 占位模板匹配。
class L10n {
  L10n._();

  static final L10n instance = L10n._();

  AppLanguage _language = AppLanguage.zh;

  AppLanguage get language => _language;

  final Map<AppLanguage, Map<String, String>> _maps = {};
  List<_Template> _templates = [];
  bool _templatesLoaded = false;
  bool _dictionariesLoaded = false;

  /// 切换语言并加载对应词典（中文直接用原文，不需要词典）。
  Future<void> use(AppLanguage language) async {
    _language = language;
    await _loadTemplates();
    await _loadDictionaries();
  }

  /// 常用入口：当前语言的翻译。
  String t(String source) {
    if (source.isEmpty || _language == AppLanguage.zh) return source;
    return translate(source, _language);
  }

  String translate(String source, AppLanguage language) {
    if (source.isEmpty || language == AppLanguage.zh) return source;

    final exact = _maps[language]?[source];
    if (exact != null && exact.isNotEmpty) return exact;

    for (final template in _templates) {
      final match = template.pattern.firstMatch(source);
      if (match == null) continue;
      final raw = template.values[language.code];
      if (raw == null || raw.isEmpty) continue;
      var out = raw;
      for (var i = 1; i <= match.groupCount; i++) {
        // 变量本身可能也是一句中文（例如运动类型），一起翻译。
        out = out.replaceFirst('{}', translate(match.group(i) ?? '', language));
      }
      return out;
    }
    return source;
  }

  /// 词条文件统一用 `[英文, 泰文, 波斯文]` 三段式，省去重复的中文 key。
  Future<void> _loadDictionaries() async {
    if (_dictionariesLoaded) return;
    const parts = ['ui_1', 'ui_2', 'ui_3', 'ui_extra', 'seed_a', 'seed_b'];
    const languages = [AppLanguage.en, AppLanguage.th, AppLanguage.fa];
    for (final part in parts) {
      try {
        final raw = await rootBundle.loadString('assets/i18n/$part.json');
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final values = entry.value;
          if (values is! List) continue;
          for (var i = 0; i < languages.length && i < values.length; i++) {
            final value = values[i]?.toString() ?? '';
            if (value.isEmpty) continue;
            _maps.putIfAbsent(languages[i], () => {})[entry.key] = value;
          }
        }
      } catch (error) {
        // 缺少某个词条文件时保持中文原文即可。
        debugPrint('L10n: failed to load $part.json: $error');
      }
    }
    _dictionariesLoaded = true;
  }

  Future<void> _loadTemplates() async {
    if (_templatesLoaded) return;
    try {
      final raw = await rootBundle.loadString('assets/i18n/templates.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final templates = <_Template>[];
      for (final item in decoded) {
        final map = (item as Map<String, dynamic>);
        final source = map['zh']?.toString() ?? '';
        if (!source.contains('{}')) continue;
        templates.add(
          _Template(source, {
            for (final language in AppLanguage.values)
              if (map[language.code] != null)
                language.code: map[language.code].toString(),
          }),
        );
      }
      // 更长的模板更具体，优先匹配。
      templates.sort((a, b) => b.source.length.compareTo(a.source.length));
      _templates = templates;
      _templatesLoaded = true;
    } catch (error) {
      debugPrint('L10n: failed to load templates.json: $error');
      _templates = const [];
    }
  }
}

class _Template {
  _Template(this.source, this.values) : pattern = _compile(source);

  final String source;
  final Map<String, String> values;
  final RegExp pattern;

  static RegExp _compile(String source) {
    final parts = source.split('{}').map(RegExp.escape).join('(.+?)');
    return RegExp('^$parts\$');
  }
}
