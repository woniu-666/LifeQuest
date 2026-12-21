import 'package:flutter/material.dart' hide Text;

import 'l10n/app_l10n.dart';
import 'l10n/app_language.dart';
import 'l10n/ui_text.dart';

import 'theme.dart';

String two(int value) => value.toString().padLeft(2, '0');

String fmtDate(DateTime date) =>
    '${date.year}.${two(date.month)}.${two(date.day)}';

String fmtDateCn(DateTime date) =>
    '${date.year} 年 ${date.month} 月 ${date.day} 日';

String fmtMonthDay(DateTime date) => '${date.month}.${date.day}';

String weekdayCn(int weekday) {
  final index = (weekday - 1) % 7;
  switch (L10n.instance.language) {
    case AppLanguage.zh:
      return const ['一', '二', '三', '四', '五', '六', '日'][index];
    case AppLanguage.en:
      return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];
    case AppLanguage.th:
      return const ['จ.', 'อ.', 'พ.', 'พฤ.', 'ศ.', 'ส.', 'อา.'][index];
    case AppLanguage.fa:
      return const ['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'][index];
  }
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// 从周一开始计算当月 1 号前面的空格数。
int mondayOffset(int year, int month) => DateTime(year, month, 1).weekday - 1;

/// 0 岁 9 月 11 日
String ageLabel(DateTime birthday, [DateTime? now]) {
  final today = dateOnly(now ?? DateTime.now());
  final birth = dateOnly(birthday);
  if (today.isBefore(birth)) return '0 岁 0 月 0 日';

  var months = (today.year - birth.year) * 12 + today.month - birth.month;
  var anchor = DateTime(birth.year, birth.month + months, birth.day);
  if (anchor.isAfter(today)) {
    months--;
    anchor = DateTime(birth.year, birth.month + months, birth.day);
  }
  final days = today.difference(anchor).inDays;
  return '${months ~/ 12} 岁 ${months % 12} 月 $days 日';
}

DateTime _safeDate(int year, int month, int day) {
  final last = daysInMonth(year, month);
  return DateTime(year, month, day > last ? last : day);
}

/// 下一个纪念日；每年重复时取今年或明年的同一天。
DateTime nextAnniversaryDate(DateTime date, [DateTime? from]) {
  final today = dateOnly(from ?? DateTime.now());
  var next = _safeDate(today.year, date.month, date.day);
  if (next.isBefore(today)) {
    next = _safeDate(today.year + 1, date.month, date.day);
  }
  return next;
}

/// 距离下一次纪念日还有几天，今天就是则返回 0。
int daysUntilNext(DateTime date, [DateTime? from]) {
  final today = dateOnly(from ?? DateTime.now());
  return nextAnniversaryDate(date, today).difference(today).inDays;
}

/// 从某一天到今天已经过去了多少天。
int daysSince(DateTime date, [DateTime? from]) {
  final today = dateOnly(from ?? DateTime.now());
  return today.difference(dateOnly(date)).inDays;
}

String newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}';

String timeGreeting() {
  final hour = DateTime.now().hour;
  if (hour < 6) return '夜里也在好好生活';
  if (hour < 11) return '早上好，慢慢来';
  if (hour < 14) return '中午好，记得吃饭';
  if (hour < 18) return '下午好，歇一会儿';
  return '晚上好，今天辛苦了';
}

/// 低干扰提示：统一使用轻柔的浮层。
void showToast(
  BuildContext context,
  String message, {
  String? action,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 2200),
        action: action == null || onAction == null
            ? null
            : SnackBarAction(
                label: L10n.instance.t(action),
                textColor: AppColors.paper,
                onPressed: onAction,
              ),
      ),
    );
}
