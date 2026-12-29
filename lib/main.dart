import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'app/app_module.dart';
import 'app/database/app_database.dart';
import 'core/.index.dart';

export 'app/app.dart' show App;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  applyDeviceOrientationPolicy();
  final db = createAppDatabase();
  runApp(KortexApp(module: AppModule(database: db)));
}
