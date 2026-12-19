import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../services/settings_controller.dart';
import '../theme/app_theme.dart';

/// Full-screen background. Material You surfaces are flat by default; a user
/// selected image can be layered underneath with adjustable blur and dim.
///
/// The background layer sits behind the Navigator (see [MaterialApp.builder])
/// and is wrapped in a [RepaintBoundary] so route transitions and tab
/// animations never invalidate or re-decode it. The decoded image is cached
/// per path as well, so rebuilding for blur/dim changes never flashes.
class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.settings, required this.child});

  final SettingsController settings;
  final Widget child;

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> {
  String? _providerPath;
  ImageProvider? _provider;

  // Wallpapers are only ever seen through a blur, so decoding them at a
  // capped width keeps memory and first-frame decode cost down without any
  // visible loss of detail.
  ImageProvider _imageFor(String path) {
    if (_providerPath != path || _provider == null) {
      _providerPath = path;
      _provider = ResizeImage(FileImage(File(path)), width: 1080, policy: ResizeImagePolicy.fit);
    }
    return _provider!;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.settings,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final path = widget.settings.backgroundPath;
        final Widget background;
        if (path == null) {
          background = RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [scheme.surface, appSurfaceWash(scheme)],
                ),
              ),
            ),
          );
        } else {
          background = RepaintBoundary(
            child: _ImageBackground(
              image: _imageFor(path),
              blurSigma: widget.settings.blurSigma,
              dim: widget.settings.dimAmount,
              scheme: scheme,
            ),
          );
        }
        return Stack(
          fit: StackFit.passthrough,
          children: [
            // Positioned.fill keeps the background bounded by whatever size the
            // child settles on, so this also works inside a scroll view (e.g.
            // the appearance preview card) where height is unbounded.
            Positioned.fill(child: IgnorePointer(child: background)),
            widget.child,
          ],
        );
      },
    );
  }
}

class _BlurSpec {
  const _BlurSpec({
    required this.generation,
    required this.width,
    required this.height,
    required this.sigma,
    required this.margin,
  });

  final int generation;
  final int width;
  final int height;
  final double sigma;
  final double margin;
}

class _ImageBackground extends StatefulWidget {
  const _ImageBackground({required this.image, required this.blurSigma, required this.dim, required this.scheme});

  final ImageProvider image;
  final double blurSigma;
  final double dim;
  final ColorScheme scheme;

  @override
  State<_ImageBackground> createState() => _ImageBackgroundState();
}

/// Paints the wallpaper as a pre-blurred bitmap instead of a live
/// [ImageFiltered] layer.
///
/// A live full-screen gaussian blur has to be re-rasterised every frame the
/// layer is invalidated (and on some backends every frame). Instead the
/// blurred result is baked once into a half-resolution texture whenever the
/// image, sigma or size changes, and the UI thread only composites that
/// texture afterwards — effectively free per frame.
class _ImageBackgroundState extends State<_ImageBackground> {
  ui.Image? _blurred;
  int _generation = 0;
  Object? _lastRequest;
  bool _rendering = false;
  _BlurSpec? _pending;

  @override
  void dispose() {
    _generation++;
    _pending = null;
    _blurred?.dispose();
    super.dispose();
  }

  void _request(Size logical, double dpr) {
    final key = Object.hash(widget.image, widget.blurSigma, logical.width.round(), logical.height.round(), dpr);
    if (key == _lastRequest) return;
    _lastRequest = key;
    _pending = _BlurSpec(
      generation: ++_generation,
      width: (logical.width * dpr * 0.5).round().clamp(48, 720),
      height: (logical.height * dpr * 0.5).round().clamp(48, 1600),
      sigma: widget.blurSigma * dpr * 0.5,
      margin: 1.08 + widget.blurSigma / 260.0,
    );
    // Single-flight: slider drags coalesce into the latest request instead of
    // queueing a blur bake per frame.
    if (!_rendering) unawaited(_pump());
  }

  Future<void> _pump() async {
    _rendering = true;
    while (mounted && _pending != null) {
      final spec = _pending!;
      _pending = null;
      await _render(spec);
    }
    _rendering = false;
  }

  Future<void> _render(_BlurSpec spec) async {
    ui.Image? source;
    ui.Picture? picture;
    ui.Image? result;
    try {
      source = await _decode(widget.image);
      if (!mounted || spec.generation != _generation) {
        source.dispose();
        return;
      }
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final sw = source.width.toDouble();
      final sh = source.height.toDouble();
      // Draw the image slightly oversized (same margin the live filter used)
      // so blurred edges fall outside the visible bounds.
      final scale = math.max(spec.width * spec.margin / sw, spec.height * spec.margin / sh);
      final dw = sw * scale;
      final dh = sh * scale;
      final dst = Rect.fromCenter(center: Offset(spec.width / 2, spec.height / 2), width: dw, height: dh);
      final paint = ui.Paint()
        ..filterQuality = FilterQuality.low
        ..imageFilter = ui.ImageFilter.blur(sigmaX: spec.sigma, sigmaY: spec.sigma, tileMode: ui.TileMode.decal);
      canvas.drawImageRect(source, Rect.fromLTWH(0, 0, sw, sh), dst, paint);
      picture = recorder.endRecording();
      result = await picture.toImage(spec.width, spec.height);
      if (!mounted || spec.generation != _generation) {
        result.dispose();
        return;
      }
      final previous = _blurred;
      setState(() => _blurred = result);
      result = null;
      previous?.dispose();
    } catch (_) {
      result?.dispose();
      // Keep the previous bitmap (or the surface placeholder) on failure.
    } finally {
      picture?.dispose();
      source?.dispose();
    }
  }

  Future<ui.Image> _decode(ImageProvider provider) {
    final completer = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete(info.image.clone());
      },
      onError: (error, stack) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.completeError(error, stack);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = widget.scheme;
    final blurSigma = widget.blurSigma;
    final dim = widget.dim;
    final isDark = scheme.brightness == Brightness.dark;
    final overlays = <Widget>[
      if (dim > 0) ColoredBox(color: Colors.black.withValues(alpha: dim)),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.surface.withValues(alpha: isDark ? 0.42 : 0.28),
              scheme.surface.withValues(alpha: 0.0),
              scheme.surface.withValues(alpha: isDark ? 0.56 : 0.38),
            ],
            stops: const [0.0, 0.38, 1.0],
          ),
        ),
      ),
    ];
    if (blurSigma <= 0.05) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: widget.image,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stack) => ColoredBox(color: scheme.surface),
          ),
          ...overlays,
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final logical = constraints.biggest;
        if (logical.isFinite && logical.width > 0 && logical.height > 0) {
          _request(logical, MediaQuery.devicePixelRatioOf(context));
        }
        final image = _blurred;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (image != null)
              RawImage(image: image, fit: BoxFit.fill, filterQuality: FilterQuality.low)
            else
              ColoredBox(color: scheme.surface),
            ...overlays,
          ],
        );
      },
    );
  }
}
