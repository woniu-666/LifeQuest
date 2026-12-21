import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'data/app_store.dart';

/// AppStore 的读取入口，底层用 Provider 在根节点注入。
abstract final class AppScope {
  static AppStore of(BuildContext context) => Provider.of<AppStore>(context);

  static AppStore read(BuildContext context) =>
      Provider.of<AppStore>(context, listen: false);
}
