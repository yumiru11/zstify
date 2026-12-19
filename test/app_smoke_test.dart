import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zstify/app.dart';
import 'package:zstify/pages/compress_tab.dart';
import 'package:zstify/services/history_controller.dart';
import 'package:zstify/services/settings_controller.dart';
import 'package:zstify/services/task_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Pin the UI language so assertions stay deterministic regardless of the
    // host locale the test runner uses.
    SharedPreferences.setMockInitialValues({'language_code': 'zh'});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.zstify.app/progress'),
      (call) async => null,
    );
  });

  Future<(SettingsController, HistoryController, TaskController)> createControllers() async {
    final settings = SettingsController();
    final history = HistoryController();
    await settings.load();
    await history.load();
    final task = TaskController();
    return (settings, history, task);
  }

  testWidgets('all four tabs render on a phone-sized screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final (settings, history, task) = await createControllers();
    await tester.pumpWidget(ZstifyApp(settings: settings, history: history, task: task));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(find.text('Zstify'), findsWidgets);

    await tester.tap(find.text('解压'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('解压归档'), findsOneWidget);

    await tester.tap(find.text('记录'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('操作记录'), findsOneWidget);

    await tester.tap(find.text('外观'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('外观与主题'), findsOneWidget);
    expect(find.text('背景图'), findsWidgets);
  });

  testWidgets('tab state survives switching back and forth', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final (settings, history, task) = await createControllers();
    await tester.pumpWidget(ZstifyApp(settings: settings, history: history, task: task));
    await tester.pump(const Duration(milliseconds: 600));

    final before = tester.state(find.byType(CompressTab, skipOffstage: false));
    await tester.tap(find.text('解压'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('记录'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('压缩'));
    await tester.pump(const Duration(milliseconds: 400));

    final after = tester.state(find.byType(CompressTab, skipOffstage: false));
    expect(identical(before, after), isTrue);
  });

  testWidgets('appearance tab renders in dark mode with a custom seed', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final (settings, history, task) = await createControllers();
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setPresetIndex(4);
    await tester.pumpWidget(ZstifyApp(settings: settings, history: history, task: task));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('外观'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('深色模式'), findsOneWidget);
  });

  testWidgets('switching the language updates the UI immediately', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final (settings, history, task) = await createControllers();
    await tester.pumpWidget(ZstifyApp(settings: settings, history: history, task: task));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('压缩'), findsOneWidget);

    await settings.setLanguageCode('ja');
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(find.text('圧縮'), findsOneWidget);
    expect(find.text('解凍'), findsOneWidget);

    await settings.setLanguageCode('en');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Compress'), findsOneWidget);
    expect(find.text('Extract'), findsOneWidget);

    await settings.setLanguageCode('ko');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('압축'), findsOneWidget);
    expect(find.text('압축 풀기'), findsOneWidget);

    await settings.setLanguageCode('zh_MS');
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(find.text('紧缩'), findsOneWidget);
    expect(find.text('榨取'), findsOneWidget);
  });

  testWidgets('appearance tab renders with a custom background image', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final dir = Directory.systemTemp.createTempSync('zstify_bg_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final bg = File('${dir.path}/bg.png')
      ..writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
        ),
      );
    SharedPreferences.setMockInitialValues({
      'language_code': 'zh',
      'background_path': bg.path,
      'monet_seed': 0xFF6750A4,
      'color_source': 'monet',
    });

    final (settings, history, task) = await createControllers();
    await tester.pumpWidget(ZstifyApp(settings: settings, history: history, task: task));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('外观'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(find.text('实时预览'), findsOneWidget);
    expect(find.text('深色模式'), findsOneWidget);
  });
}
