import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/l10n.dart';
import '../services/native_service.dart';
import 'm3_card.dart';
import 'sym_icon.dart';

/// Shown while the "All files access" permission is missing.
///
/// Without it every input/output file has to be opened through SAF, which costs
/// a binder round-trip per file. For a folder with thousands of files that
/// dominates the total time (tens of seconds before zstd even starts), so this
/// banner offers the one-tap permission request that enables the direct path.
class SpeedAccessBanner extends StatefulWidget {
  const SpeedAccessBanner({super.key});

  @override
  State<SpeedAccessBanner> createState() => _SpeedAccessBannerState();
}

class _SpeedAccessBannerState extends State<SpeedAccessBanner> with WidgetsBindingObserver {
  bool _granted = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final ok = await NativeService.instance.hasAllFilesAccess();
    if (!mounted) return;
    if (ok != _granted) setState(() => _granted = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_granted) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: M3Card(
        tone: CardTone.secondary,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            const SymIcon(Symbols.speed_rounded, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.speedTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    l10n.speedDesc,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () => NativeService.instance.requestAllFilesAccess(),
              child: Text(l10n.browserGrant),
            ),
          ],
        ),
      ),
    );
  }
}
