import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_l10n.dart';
import 'app_language.dart';

/// 全局语言设置：保存在本机，不跟账号走，登录页也会跟着切换。
class LocaleStore extends ChangeNotifier {
  LocaleStore._();

  static final LocaleStore instance = LocaleStore._();

  static const _storageKey = 'lifequest_language_v1';

  AppLanguage _language = AppLanguage.zh;

  AppLanguage get language => _language;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _language = AppLanguage.fromCode(prefs.getString(_storageKey));
    await L10n.instance.use(_language);
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (language == _language) return;
    _language = language;
    await L10n.instance.use(language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, language.code);
    notifyListeners();
  }
}
