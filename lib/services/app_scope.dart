import 'package:material_ui/material_ui.dart';

import 'history_controller.dart';
import 'settings_controller.dart';
import 'task_controller.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settings,
    required this.history,
    required this.task,
    required super.child,
  });

  final SettingsController settings;
  final HistoryController history;
  final TaskController task;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

class DynamicSchemesScope extends InheritedWidget {
  const DynamicSchemesScope({
    super.key,
    required this.light,
    required this.dark,
    required super.child,
  });

  final ColorScheme? light;
  final ColorScheme? dark;

  bool get supported => light != null && dark != null;

  static DynamicSchemesScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DynamicSchemesScope>();
    return scope ?? const DynamicSchemesScope(light: null, dark: null, child: SizedBox.shrink());
  }

  @override
  bool updateShouldNotify(DynamicSchemesScope oldWidget) => oldWidget.light != light || oldWidget.dark != dark;
}
