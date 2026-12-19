import 'package:material_ui/material_ui.dart';

/// Renders a Material Symbol with variable-font axes.
///
/// [Icon] does not expose [FontVariation]s, so the glyph is painted with
/// [RichText] directly. Always pass const [IconData] literals from
/// `package:material_symbols_icons/symbols.dart`; dynamically constructed
/// [IconData] is stripped by icon tree-shaking in release builds.
class SymIcon extends StatelessWidget {
  const SymIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.fill = 0,
    this.weight = 400,
    this.grade = 0,
    this.shadows = const [],
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;

  /// 0 = outlined, 1 = filled.
  final double fill;

  /// 100..700.
  final double weight;

  /// -50..200.
  final double grade;

  final List<Shadow> shadows;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final opticalSize = size <= 20 ? 20.0 : size <= 24 ? 24.0 : size <= 40 ? 32.0 : 48.0;
    final effectiveColor = color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final glyph = SizedBox(
      width: size,
      height: size,
      child: Align(
        child: RichText(
          textDirection: Directionality.of(context),
          softWrap: false,
          overflow: TextOverflow.visible,
          textScaler: TextScaler.noScaling,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              inherit: false,
              color: effectiveColor,
              fontSize: size,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              shadows: shadows.isEmpty ? null : shadows,
              fontVariations: <FontVariation>[
                FontVariation('FILL', fill),
                FontVariation('wght', weight),
                if (grade != 0) FontVariation('GRAD', grade),
                FontVariation('opsz', opticalSize),
              ],
            ),
          ),
        ),
      ),
    );
    if (semanticLabel == null) return glyph;
    return Semantics(label: semanticLabel, child: ExcludeSemantics(child: glyph));
  }
}
