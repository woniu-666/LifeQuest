import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 把 JSON 写进应用文档目录，返回文件路径；失败时返回 null。
Future<String?> saveDataFile(String json, String name) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$name.json');
    await file.writeAsString(json);
    return file.path;
  } catch (_) {
    return null;
  }
}
