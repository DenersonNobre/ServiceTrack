import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import 'app/app_module.dart';
import 'core/.index.dart';
import 'core/database/core_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  applyDeviceOrientationPolicy();
  final db = await createCoreDatabase();
  runApp(KortexApp(module: AppModule(database: db)));
}
