import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DailyQuote {
  const DailyQuote(this.text, this.from);

  final String text;
  final String from;

  factory DailyQuote.fromJson(Map<String, dynamic> json) =>
      DailyQuote(json['text'] as String? ?? '', json['from'] as String? ?? '');

  Map<String, dynamic> toJson() => {'text': text, 'from': from};
}

/// 网络请求 + 最近一次结果缓存，失败时回到缓存。
class QuoteService {
  static const _cacheKey = 'lifequest_quote_v1';

  static Future<DailyQuote?> readCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      return DailyQuote.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<DailyQuote> fetch() async {
    final response = await http
        .get(Uri.parse('https://v1.hitokoto.cn/?c=k&encode=json'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final map = jsonDecode(utf8.decode(response.bodyBytes));
    if (map is! Map<String, dynamic>) {
      throw Exception('数据格式不太对');
    }
    final text = (map['hitokoto'] as String? ?? '').trim();
    if (text.isEmpty) {
      throw Exception('这次没有捞到句子');
    }
    final quote = DailyQuote(text, (map['from'] as String? ?? '').trim());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(quote.toJson()));
    return quote;
  }
}
