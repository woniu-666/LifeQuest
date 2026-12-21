import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_l10n.dart';
import '../l10n/app_language.dart';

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

  /// 非中文界面使用内置句子，保证整页语言一致。
  static const Map<AppLanguage, List<DailyQuote>> _builtin = {
    AppLanguage.en: [
      DailyQuote(
        'Life is what happens when you are busy making other plans.',
        'John Lennon',
      ),
      DailyQuote(
        'The days are long, but the years are short.',
        'Gretchen Rubin',
      ),
      DailyQuote('Little by little, one travels far.', 'J.R.R. Tolkien'),
      DailyQuote(
        'Enjoy the little things, for one day you may look back and realize they were the big things.',
        'Robert Brault',
      ),
    ],
    AppLanguage.th: [
      DailyQuote(
        'ชีวิตคือสิ่งที่เกิดขึ้นระหว่างที่คุณกำลังวางแผนอย่างอื่น',
        'จอห์น เลนนอน',
      ),
      DailyQuote('วันคืนยาวนาน แต่ปีสั้นนัก', 'เกร็ทเชน รูบิน'),
      DailyQuote('ทีละนิดทีละหน่อย ก็ไปได้ไกล', 'เจ. อาร์. อาร์. โทลคีน'),
      DailyQuote(
        'มีความสุขกับสิ่งเล็ก ๆ เพราะสักวันมันอาจเป็นสิ่งใหญ่',
        'โรเบิร์ต บราอูลท์',
      ),
    ],
    AppLanguage.fa: [
      DailyQuote(
        'زندگی همان چیزی است که وقتی مشغول برنامه‌ریزی برای چیزهای دیگر هستی اتفاق می‌افتد.',
        'جان لنون',
      ),
      DailyQuote('روزها طولانی‌اند، اما سال‌ها کوتاه.', 'گرچن روبین'),
      DailyQuote(
        'کم‌کم، قدم به قدم، راه دوری پیموده می‌شود.',
        'جی. آر. آر. تالکین',
      ),
      DailyQuote(
        'از چیزهای کوچک لذت ببر، شاید روزی بفهمی همان‌ها بزرگ بودند.',
        'رابرت برالت',
      ),
    ],
  };

  static DailyQuote _builtinQuote(AppLanguage language) {
    final list = _builtin[language] ?? _builtin[AppLanguage.en]!;
    return list[DateTime.now().day % list.length];
  }

  static Future<DailyQuote?> readCache() async {
    if (L10n.instance.language != AppLanguage.zh) return null;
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
    final language = L10n.instance.language;
    if (language != AppLanguage.zh) return _builtinQuote(language);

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
