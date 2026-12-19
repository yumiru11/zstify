import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../services/task_controller.dart';
import 'sym_icon.dart';

Future<void> showTaskProgressSheet(BuildContext context, TaskController task) {
  return showModalBottomSheet<void>(
    context: context,
    barrierColor: appModalBarrierColor(context),
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
    builder: (_) => TaskProgressSheet(task: task),
  );
}

class TaskProgressSheet extends StatefulWidget {
  const TaskProgressSheet({super.key, required this.task});
  final TaskController task;

  @override
  State<TaskProgressSheet> createState() => _TaskProgressSheetState();
}

class _TaskProgressSheetState extends State<TaskProgressSheet> {
  bool _wasActive = false;
  bool _popping = false;

  @override
  void initState() {
    super.initState();
    _wasActive = widget.task.active;
    widget.task.addListener(_onTaskChanged);
    if (!_wasActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_popping && Navigator.of(context).canPop()) {
          _popping = true;
          Navigator.of(context).pop();
        }
      });
    }
  }

  @override
  void dispose() {
    widget.task.removeListener(_onTaskChanged);
    super.dispose();
  }

  void _onTaskChanged() {
    if (!mounted) return;
    if (_wasActive && !widget.task.active && !_popping) {
      _popping = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
    }
    _wasActive = widget.task.active;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final percentText = task.isIndeterminate ? l10n.progressPreparing : formatPercent(task.progress * 100, decimals: 0);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LoadingIndicator.contained(
                value: task.isIndeterminate ? null : task.progress,
                constraints: const BoxConstraints.tightFor(width: 64, height: 64),
                containerShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                semanticsLabel: l10n.progressTaskSem,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.phaseLabel(l10n),
                      style: theme.textTheme.headlineSmallEmphasized!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.currentName.isEmpty
                          ? (task.isCompress ? l10n.progressPrepareCompress : l10n.progressPrepareExtract)
                          : localizeNativeProgress(l10n, task.currentName),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  percentText,
                  style: theme.textTheme.titleMediumEmphasized!.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Ease the displayed value between progress events so byte jumps
          // (and the final stretch of a tar extraction) glide instead of
          // snapping.
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: task.isIndeterminate ? 0.0 : task.progress),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: task.isIndeterminate ? null : value,
                  minHeight: 10,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                task.totalBytes > 0
                    ? '${formatBytes(task.processedBytes)} / ${formatBytes(task.totalBytes)}'
                    : l10n.progressCalculatingTotal,
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
              ),
              Text(
                task.isIndeterminate ? '' : formatPercent(task.progress * 100, decimals: 1),
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppPalette.of(context).cardStrong,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.28),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Metric(
                    icon: Symbols.speed_rounded,
                    label: l10n.progressSpeed,
                    value: task.speedBps > 0 ? formatSpeed(task.speedBps) : '—',
                  ),
                ),
                Container(width: 1, height: 38, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                Expanded(
                  child: _Metric(
                    icon: Symbols.timer_rounded,
                    label: l10n.progressEta,
                    value: task.isIndeterminate ? l10n.progressCalculating : formatEta(task.etaMs, l10n),
                  ),
                ),
                Container(width: 1, height: 38, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                Expanded(
                  child: _Metric(
                    icon: task.isCompress ? Symbols.archive_rounded : Symbols.folder_open_rounded,
                    label: task.isCompress ? l10n.progressWritten : l10n.progressExtractProgress,
                    value: task.isCompress ? formatBytes(task.outputBytes) : percentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SymIcon(Symbols.info_rounded, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.progressNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: task.cancelling ? null : () => task.cancel(),
            icon: SymIcon(task.cancelling ? Symbols.hourglass_top_rounded : Symbols.close_rounded, size: 20),
            label: Text(task.cancelling ? l10n.progressCancelling : l10n.progressCancelTask),
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
              backgroundColor: WidgetStatePropertyAll(scheme.errorContainer),
              foregroundColor: WidgetStatePropertyAll(scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SymIcon(icon, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmallEmphasized!.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

/// Compact floating progress capsule shown above the navigation bar.
class ActiveTaskPill extends StatelessWidget {
  const ActiveTaskPill({super.key, required this.task});
  final TaskController task;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: task,
      builder: (context, _) {
        if (!task.active) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final l10n = context.l10n;
        final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(26));
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Material(
            color: scheme.surfaceContainerHigh,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            elevation: 0,
            child: InkWell(
              onTap: () => showTaskProgressSheet(context, task),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [
                    LoadingIndicator.contained(
                      value: task.isIndeterminate ? null : task.progress,
                      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                      containerShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      semanticsLabel: l10n.progressTaskActiveSem,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${task.phaseLabel(l10n)} · ${task.isIndeterminate ? l10n.progressPreparing : formatPercent(task.progress * 100, decimals: 0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
                          ),
                          if (task.currentName.isNotEmpty)
                            Text(
                              localizeNativeProgress(l10n, task.currentName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: task.cancelling ? null : () => task.cancel(),
                      icon: const SymIcon(Symbols.close_rounded, size: 20),
                      tooltip: l10n.progressCancelTask,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
