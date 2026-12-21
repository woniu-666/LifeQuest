import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<String?> saveNoteImage(Uint8List bytes, String name) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File('${directory.path}/$name.png');
  await file.writeAsBytes(bytes);
  return file.path;
}
