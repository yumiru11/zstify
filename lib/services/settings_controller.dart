import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import 'palette_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController();

  late SharedPreferences _prefs;
  bool _loaded = false;

  ThemeMode _themeMode = ThemeMode.system;
  ColorSource _colorSource = ColorSource.preset;
  int _presetIndex = 0;
  DynamicSchemeVariant _schemeVariant = DynamicSchemeVariant.tonalSpot;
  double _contrastLevel = 0.0;
  String? _backgroundPath;
  double _blurSigma = 18.0;
  double _dimAmount = 0.16;
  int? _monetSeedArgb;
  List<int> _monetPalette = const [];
  String? _outputTreeUri;
  String? _outputTreeName;
  String? _lastPickerPath;
  bool _extracting = false;
  String? _languageCode;

  bool get loaded => _loaded;
  ThemeMode get themeMode => _themeMode;
  ColorSource get colorSource => _colorSource;
  int get presetIndex => _presetIndex;
  DynamicSchemeVariant get schemeVariant => _schemeVariant;
  double get contrastLevel => _contrastLevel;
  String? get backgroundPath {
    final path = _backgroundPath;
    if (path == null) return null;
    return File(path).existsSync() ? path : null;
  }

  double get blurSigma => _blurSigma;
  double get dimAmount => _dimAmount;
  int? get monetSeedArgb => _monetSeedArgb;
  List<Color> get monetColors => _monetPalette.map(Color.new).toList(growable: false);
  Color? get monetSeed => _monetSeedArgb == null ? null : Color(_monetSeedArgb!);
  bool get isExtracting => _extracting;
  bool get hasBackgroundImage => backgroundPath != null;
  bool get hasMonet => _monetSeedArgb != null;
  String? get outputTreeUri => _outputTreeUri;
  String? get outputTreeName => _outputTreeName;
  String outputDisplayName(AppLocalizations l10n) =>
      _outputTreeUri == null ? l10n.commonDefaultOutputLocation : (_outputTreeName ?? l10n.commonCustomFolder);

  /// Language chosen in settings; `null` follows the system locale.
  String? get languageCode => _languageCode;
  Locale? get localeOverride {
    final code = _languageCode;
    if (code == null) return null;
    final parts = code.split('_');
    return parts.length == 2 ? Locale(parts[0], parts[1]) : Locale(code);
  }

  static const List<String> supportedLanguageCodes = ['zh', 'en', 'ja', 'ko', 'zh_MS'];
  String? get lastPickerPath => _lastPickerPath;

  Color get presetColor => kSeedPresets[_presetIndex.clamp(0, kSeedPresets.length - 1)].color;

  Color get seedColor {
    if (_colorSource == ColorSource.monet && _monetSeedArgb != null) {
      return Color(_monetSeedArgb!);
    }
    return presetColor;
  }

  /// Variants that rotate the seed hue away from the selected color.
  static bool _isHueRotating(DynamicSchemeVariant variant) {
    return variant == DynamicSchemeVariant.expressive ||
        variant == DynamicSchemeVariant.rainbow ||
        variant == DynamicSchemeVariant.fruitSalad;
  }

  SchemeVariantOption get variantOption => kSchemeVariants.firstWhere(
        (o) => o.variant == _schemeVariant,
        orElse: () => kSchemeVariants.first,
      );

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _themeMode = switch (_prefs.getString('theme_mode')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _colorSource = switch (_prefs.getString('color_source')) {
      'monet' => ColorSource.monet,
      'dynamic' => ColorSource.dynamic,
      _ => ColorSource.preset,
    };
    _presetIndex = (_prefs.getInt('preset_index') ?? 0).clamp(0, kSeedPresets.length - 1);
    final variantName = _prefs.getString('scheme_variant');
    _schemeVariant = DynamicSchemeVariant.values.firstWhere(
      (v) => v.name == variantName,
      orElse: () => DynamicSchemeVariant.tonalSpot,
    );
    // Earlier builds defaulted to the hue-rotating expressive variant, which
    // made every seed color look green. Migrate that implicit default once.
    final appearanceVersion = _prefs.getInt('appearance_version') ?? 0;
    if (appearanceVersion < 2) {
      if (_schemeVariant == DynamicSchemeVariant.expressive) {
        _schemeVariant = DynamicSchemeVariant.tonalSpot;
      }
      await _prefs.setInt('appearance_version', 2);
      await _prefs.setString('scheme_variant', _schemeVariant.name);
    }
    _contrastLevel = _prefs.getDouble('contrast_level') ?? 0.0;
    _backgroundPath = _prefs.getString('background_path');
    if (_backgroundPath != null && !File(_backgroundPath!).existsSync()) {
      _backgroundPath = null;
    }
    _blurSigma = (_prefs.getDouble('blur_sigma') ?? 18.0).clamp(0.0, 40.0);
    _dimAmount = (_prefs.getDouble('dim_amount') ?? 0.16).clamp(0.0, 0.75);
    _monetSeedArgb = _prefs.getInt('monet_seed');
    final paletteRaw = _prefs.getString('monet_palette');
    if (paletteRaw != null) {
      try {
        final list = jsonDecode(paletteRaw);
        if (list is List) {
          _monetPalette = list.map((e) => (e as num).toInt()).toList(growable: false);
        }
      } catch (_) {
        _monetPalette = const [];
      }
    }
    _outputTreeUri = _prefs.getString('output_tree_uri');
    final treeName = _prefs.getString('output_tree_name');
    // Older builds stored the Chinese fallback label itself; treat it as unset
    // so the label can be localized at render time.
    _outputTreeName = (treeName == null || treeName == '自定义文件夹') ? null : treeName;
    final language = _prefs.getString('language_code');
    _languageCode = supportedLanguageCodes.contains(language) ? language : null;
    _lastPickerPath = _prefs.getString('last_picker_path');
    if (_backgroundPath != null && _monetSeedArgb == null) {
      await _extractMonet(switchSource: false, notify: false);
    }
    if (_colorSource == ColorSource.monet && _monetSeedArgb == null) {
      _colorSource = ColorSource.preset;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveAppearance() async {
    await _prefs.setString('theme_mode', _themeMode.name);
    await _prefs.setString('color_source', _colorSource.name);
    await _prefs.setInt('preset_index', _presetIndex);
    await _prefs.setString('scheme_variant', _schemeVariant.name);
    await _prefs.setDouble('contrast_level', _contrastLevel);
    await _prefs.setString('background_path', _backgroundPath ?? '');
    if (_backgroundPath == null) {
      await _prefs.remove('background_path');
    }
    await _prefs.setDouble('blur_sigma', _blurSigma);
    await _prefs.setDouble('dim_amount', _dimAmount);
    if (_monetSeedArgb != null) {
      await _prefs.setInt('monet_seed', _monetSeedArgb!);
    } else {
      await _prefs.remove('monet_seed');
    }
    await _prefs.setString('monet_palette', jsonEncode(_monetPalette));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString('theme_mode', mode.name);
  }

  Future<void> setColorSource(ColorSource source) async {
    if (source == ColorSource.monet && !hasMonet) {
      if (backgroundPath != null) {
        await _extractMonet(switchSource: true);
      }
      return;
    }
    _colorSource = source;
    notifyListeners();
    await _prefs.setString('color_source', source.name);
  }

  Future<void> setPresetIndex(int index) async {
    _presetIndex = index.clamp(0, kSeedPresets.length - 1);
    _colorSource = ColorSource.preset;
    notifyListeners();
    await _prefs.setInt('preset_index', _presetIndex);
    await _prefs.setString('color_source', _colorSource.name);
  }

  Future<void> setSchemeVariant(DynamicSchemeVariant variant) async {
    _schemeVariant = variant;
    notifyListeners();
    await _prefs.setString('scheme_variant', variant.name);
  }

  Future<void> setContrastLevel(double level) async {
    _contrastLevel = level;
    notifyListeners();
    await _prefs.setDouble('contrast_level', level);
  }

  void previewBlur(double sigma) {
    _blurSigma = sigma.clamp(0.0, 40.0);
    notifyListeners();
  }

  void previewDim(double amount) {
    _dimAmount = amount.clamp(0.0, 0.75);
    notifyListeners();
  }

  Future<void> commitBackgroundEffects() async {
    await _prefs.setDouble('blur_sigma', _blurSigma);
    await _prefs.setDouble('dim_amount', _dimAmount);
  }

  Future<bool> _extractMonet({required bool switchSource, bool notify = true}) async {
    final path = _backgroundPath;
    if (path == null) return false;
    if (notify) {
      _extracting = true;
      notifyListeners();
    }
    final result = await PaletteService.extractFromFile(path);
    _extracting = false;
    if (result == null) {
      if (notify) notifyListeners();
      return false;
    }
    _monetSeedArgb = result.seed.toARGB32();
    _monetPalette = result.colors.map((c) => c.toARGB32()).toList(growable: false);
    if (switchSource) {
      _colorSource = ColorSource.monet;
      // Hue-rotating variants hide the wallpaper's own colors; keep Monet
      // faithful to the extracted seed.
      if (_isHueRotating(_schemeVariant)) {
        _schemeVariant = DynamicSchemeVariant.tonalSpot;
      }
    }
    if (notify) notifyListeners();
    return true;
  }

  Future<bool> setBackgroundImage(String path) async {
    _backgroundPath = path;
    _extracting = true;
    notifyListeners();
    final ok = await _extractMonet(switchSource: true, notify: false);
    _extracting = false;
    if (!ok) {
      _colorSource = ColorSource.preset;
    }
    notifyListeners();
    await _saveAppearance();
    return ok;
  }

  Future<bool> refreshMonet() async {
    final ok = await _extractMonet(switchSource: true);
    if (ok) await _saveAppearance();
    return ok;
  }

  Future<void> removeBackgroundImage() async {
    _backgroundPath = null;
    _monetSeedArgb = null;
    _monetPalette = const [];
    if (_colorSource == ColorSource.monet) _colorSource = ColorSource.preset;
    notifyListeners();
    await _saveAppearance();
  }

  Future<void> setLanguageCode(String? code) async {
    final next = supportedLanguageCodes.contains(code) ? code : null;
    if (next == _languageCode) return;
    _languageCode = next;
    notifyListeners();
    if (next == null) {
      await _prefs.remove('language_code');
    } else {
      await _prefs.setString('language_code', next);
    }
  }

  Future<void> setLastPickerPath(String path) async {
    if (_lastPickerPath == path) return;
    _lastPickerPath = path;
    await _prefs.setString('last_picker_path', path);
  }

  Future<void> setOutputTree({String? uri, String? name}) async {
    _outputTreeUri = uri;
    _outputTreeName = name;
    notifyListeners();
    if (uri == null) {
      await _prefs.remove('output_tree_uri');
      await _prefs.remove('output_tree_name');
    } else {
      await _prefs.setString('output_tree_uri', uri);
      if (name == null) {
        await _prefs.remove('output_tree_name');
      } else {
        await _prefs.setString('output_tree_name', name);
      }
    }
  }

  Future<void> resetAppearance() async {
    _themeMode = ThemeMode.system;
    _colorSource = ColorSource.preset;
    _presetIndex = 0;
    _schemeVariant = DynamicSchemeVariant.tonalSpot;
    _contrastLevel = 0.0;
    _backgroundPath = null;
    _blurSigma = 18.0;
    _dimAmount = 0.16;
    _monetSeedArgb = null;
    _monetPalette = const [];
    notifyListeners();
    await _saveAppearance();
  }
}
