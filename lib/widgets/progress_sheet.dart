import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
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
    final percentText = task.isIndeterminate ? '准备中' : formatPercent(task.progress * 100, decimals: 0);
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
                semanticsLabel: '任务进度',
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.phaseLabel,
                      style: theme.textTheme.headlineSmallEmphasized!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.currentName.isEmpty ? (task.isCompress ? '准备压缩参数' : '准备解压归档') : task.currentName,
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
                    : '正在计算总量…',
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
                    label: '速度',
                    value: task.speedBps > 0 ? formatSpeed(task.speedBps) : '—',
                  ),
                ),
                Container(width: 1, height: 38, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                Expanded(
                  child: _Metric(
                    icon: Symbols.timer_rounded,
                    label: '预计剩余',
                    value: task.isIndeterminate ? '计算中' : formatEta(task.etaMs),
                  ),
                ),
                Container(width: 1, height: 38, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                Expanded(
                  child: _Metric(
                    icon: task.isCompress ? Symbols.archive_rounded : Symbols.folder_open_rounded,
                    label: task.isCompress ? '已写入' : '解压进度',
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
                  '压缩与解压都在本机后台线程执行。关闭此面板不会中断任务，可从底部进度胶囊重新打开。',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: task.cancelling ? null : () => task.cancel(),
            icon: SymIcon(task.cancelling ? Symbols.hourglass_top_rounded : Symbols.close_rounded, size: 20),
            label: Text(task.cancelling ? '正在取消…' : '取消任务'),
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
                      semanticsLabel: '任务进行中',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${task.phaseLabel} · ${task.isIndeterminate ? '准备中' : formatPercent(task.progress * 100, decimals: 0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
                          ),
                          if (task.currentName.isNotEmpty)
                            Text(
                              task.currentName,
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
                      tooltip: '取消任务',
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
