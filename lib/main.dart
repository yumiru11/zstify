import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/history_controller.dart';
import 'services/settings_controller.dart';
import 'services/task_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final settings = SettingsController();
  final history = HistoryController();
  await Future.wait([settings.load(), history.load()]);
  final task = TaskController();
  runApp(ZstifyApp(settings: settings, history: history, task: task));
}
