import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

class PaletteResult {
  const PaletteResult({required this.seed, required this.colors});
  final Color seed;
  final List<Color> colors;
}

/// Extracts a Monet-style seed + ranked palette from an image using the same
/// quantizer (Celebi) and scoring logic as Material Color Utilities.
class PaletteService {
  static Future<PaletteResult?> extractFromFile(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      return await extractFromBytes(bytes);
    } catch (_) {
      return null;
    }
  }

  static Future<PaletteResult?> extractFromBytes(Uint8List bytes) async {
    ui.Codec? codec;
    ui.Image? image;
    try {
      codec = await ui.instantiateImageCodec(bytes, targetWidth: 96);
      final frame = await codec.getNextFrame();
      image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      final pixels = <int>[];
      final count = image.width * image.height;
      for (var i = 0; i < count; i++) {
        final offset = i * 4;
        final r = data.getUint8(offset);
        final g = data.getUint8(offset + 1);
        final b = data.getUint8(offset + 2);
        final a = data.getUint8(offset + 3);
        if (a < 128) continue;
        pixels.add((a << 24) | (r << 16) | (g << 8) | b);
      }
      if (pixels.isEmpty) return null;
      final quantized = await QuantizerCelebi().quantize(pixels, 24);
      final scored = Score.score(quantized.colorToCount, desired: 6);
      if (scored.isEmpty) return null;
      return PaletteResult(
        seed: Color(scored.first),
        colors: scored.map(Color.new).toList(growable: false),
      );
    } catch (_) {
      return null;
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }
}
