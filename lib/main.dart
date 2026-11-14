import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/app_controller.dart';
import 'core/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // iPhone-only portrait lock matching Info.plist.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  final db = await AppDatabase.open();
  final controller = MozakraController(database: db);
  await controller.initialize();

  runApp(MozakraApp(controller: controller));
}
