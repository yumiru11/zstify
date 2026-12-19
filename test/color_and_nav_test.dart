import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zstify/services/settings_controller.dart';
import 'package:zstify/widgets/expressive_nav_bar.dart';
import 'package:zstify/widgets/sym_icon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('seed presets drive primary and primaryContainer with the default variant', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();

    expect(settings.schemeVariant, DynamicSchemeVariant.tonalSpot);
    await settings.setPresetIndex(0);
    final purple = ColorScheme.fromSeed(
      seedColor: settings.seedColor,
      dynamicSchemeVariant: settings.schemeVariant,
    );
    await settings.setPresetIndex(4);
    final green = ColorScheme.fromSeed(
      seedColor: settings.seedColor,
      dynamicSchemeVariant: settings.schemeVariant,
    );

    expect(purple.primary, isNot(green.primary));
    expect(purple.primaryContainer, isNot(green.primaryContainer));
    // The old expressive default rotated purple seeds towards green; make
    // sure the default keeps the seed's own hue family.
    expect(HSLColor.fromColor(purple.primary).hue, greaterThan(230));
    expect(HSLColor.fromColor(green.primary).hue, inInclusiveRange(70, 170));
  });

  test('legacy expressive preference migrates to tonalSpot once', () async {
    SharedPreferences.setMockInitialValues({
      'scheme_variant': 'expressive',
      'appearance_version': 1,
    });
    final settings = SettingsController();
    await settings.load();
    expect(settings.schemeVariant, DynamicSchemeVariant.tonalSpot);
  });

  testWidgets('navigation icons morph fill and weight during the spring', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Center(
                child: SizedBox(
                  width: 390,
                  child: ExpressiveNavBar(
                    selectedIndex: index,
                    onSelected: (next) => setState(() => index = next),
                    destinations: const [
                      NavDestination(icon: Symbols.compress_rounded, label: '压缩'),
                      NavDestination(icon: Symbols.unarchive_rounded, label: '解压'),
                      NavDestination(icon: Symbols.history_rounded, label: '记录'),
                      NavDestination(icon: Symbols.palette_rounded, label: '外观'),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();

    FontVariation? variationOf(int iconIndex, String axis) {
      // SymIcon paints the glyph with a RichText whose style carries the axes.
      final richText = tester.widget<RichText>(
        find.descendant(
          of: find.byType(SymIcon).at(iconIndex),
          matching: find.byType(RichText),
        ),
      );
      final span = richText.text as TextSpan;
      for (final v in span.style!.fontVariations ?? const <FontVariation>[]) {
        if (v.axis == axis) return v;
      }
      return null;
    }

    expect(variationOf(0, 'FILL')!.value, 1);
    expect(variationOf(0, 'wght')!.value, 700);
    expect(variationOf(2, 'FILL')!.value, 0);
    expect(variationOf(2, 'wght')!.value, 400);

    await tester.tap(find.text('记录'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));

    final midFill = variationOf(2, 'FILL')!.value;
    final midWeight = variationOf(2, 'wght')!.value;
    expect(midFill, greaterThan(0.02));
    expect(midFill, lessThan(0.98));
    expect(midWeight, greaterThan(400));
    expect(midWeight, lessThan(700));
    // The pill passes over the middle destination, so its glyph lights up too.
    expect(variationOf(1, 'FILL')!.value, greaterThan(0.02));
    expect(variationOf(1, 'FILL')!.value, lessThan(0.98));

    await tester.pump(const Duration(milliseconds: 1400));
    expect(variationOf(2, 'FILL')!.value, closeTo(1, 0.001));
    expect(variationOf(2, 'wght')!.value, closeTo(700, 0.01));
    expect(variationOf(0, 'FILL')!.value, closeTo(0, 0.001));
  });
}
