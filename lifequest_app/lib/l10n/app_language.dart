/// 应用支持的语言。顺序就是设置页里展示的顺序。
enum AppLanguage {
  zh('zh', '中文', 'Chinese'),
  en('en', 'English', 'English'),
  th('th', 'ไทย', 'Thai'),
  fa('fa', 'فارسی', 'Persian');

  const AppLanguage(this.code, this.label, this.englishLabel);

  final String code;

  /// 用该语言自己的写法展示，避免看不懂。
  final String label;
  final String englishLabel;

  static AppLanguage fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return AppLanguage.zh;
  }
}
