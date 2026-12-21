import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAccount {
  const LocalAccount({
    required this.username,
    required this.salt,
    required this.hash,
    required this.createdAt,
  });

  final String username;
  final String salt;
  final String hash;
  final DateTime createdAt;

  factory LocalAccount.fromJson(String username, Map<String, dynamic> json) =>
      LocalAccount(
        username: username,
        salt: json['salt'] as String? ?? '',
        hash: json['hash'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
    'salt': salt,
    'hash': hash,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// 本地账号：密码只保存加盐哈希，不落明文，也不联网。
class AuthStore extends ChangeNotifier {
  static const _accountsKey = 'lifequest_accounts_v1';
  static const _sessionKey = 'lifequest_session_v1';
  static const legacyDataKey = 'lifequest_state_v1';

  static final RegExp _namePattern = RegExp(
    r'^[A-Za-z0-9_\u4e00-\u9fa5]{3,16}$',
  );

  final Map<String, LocalAccount> _accounts = {};
  String? _currentUser;
  bool _loaded = false;

  bool get loaded => _loaded;
  bool get hasAccounts => _accounts.isNotEmpty;
  String? get currentUser => _currentUser;
  bool get loggedIn => _currentUser != null;
  LocalAccount? get account =>
      _currentUser == null ? null : _accounts[_currentUser];

  /// 第一个注册的账号会继承旧版本留下的本地数据。
  String? get firstAccount => _accounts.isEmpty ? null : _accounts.keys.first;

  static String dataKeyFor(String username) => '${legacyDataKey}_$username';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((name, value) {
          if (value is Map<String, dynamic>) {
            _accounts[name] = LocalAccount.fromJson(name, value);
          }
        });
      } catch (_) {
        // 账号文件损坏时安静地回到登录页，不覆盖原数据。
      }
    }
    final session = prefs.getString(_sessionKey);
    if (session != null && _accounts.containsKey(session)) {
      _currentUser = session;
    }
    _loaded = true;
    notifyListeners();
  }

  String? validateName(String value) {
    final name = value.trim();
    if (name.isEmpty) return '先写一个用户名';
    if (!_namePattern.hasMatch(name)) {
      return '用户名 3-16 位，可用中文、字母、数字、下划线';
    }
    return null;
  }

  String? validatePassword(String value) {
    if (value.isEmpty) return '还没有输入密码';
    if (value.length < 6) return '密码至少 6 位';
    if (value.length > 32) return '密码最多 32 位';
    if (value.contains(' ')) return '密码里不要有空格';
    return null;
  }

  Future<String?> register({
    required String username,
    required String password,
    required String confirm,
  }) async {
    final name = username.trim();
    final nameError = validateName(name);
    if (nameError != null) return nameError;
    final passwordError = validatePassword(password);
    if (passwordError != null) return passwordError;
    if (password != confirm) return '两次输入的密码不一样';
    if (_accounts.containsKey(name)) return '这个名字已经有人用了，换一个吧';

    final salt = _makeSalt();
    _accounts[name] = LocalAccount(
      username: name,
      salt: salt,
      hash: _hash(salt, password),
      createdAt: DateTime.now(),
    );
    await _saveAccounts();
    await _setSession(name);
    _currentUser = name;
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String username,
    required String password,
  }) async {
    final name = username.trim();
    if (name.isEmpty) return '先写一下用户名';
    if (password.isEmpty) return '还没有输入密码';
    final account = _accounts[name];
    if (account == null) return '还没有这个账号，先注册一个吧';
    if (_hash(account.salt, password) != account.hash) {
      return '密码不太对，再试一次';
    }
    await _setSession(name);
    _currentUser = name;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _saveAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountsKey,
      jsonEncode(_accounts.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }

  Future<void> _setSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
  }

  static String _makeSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// 加盐 + 多轮 SHA-256，只用于本地演示，仍建议使用独立密码。
  static String _hash(String salt, String password) {
    var digest = sha256.convert(utf8.encode('$salt::$password'));
    for (var i = 0; i < 600; i++) {
      digest = sha256.convert([...digest.bytes, ...utf8.encode(salt)]);
    }
    return digest.toString();
  }
}
