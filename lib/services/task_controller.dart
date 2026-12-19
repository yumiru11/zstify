import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'native_service.dart';

class TaskController extends ChangeNotifier {
  TaskController() {
    _sub = NativeService.instance.progressStream.listen(_onProgress, onError: (_) {});
  }

  StreamSubscription<Map<String, dynamic>>? _sub;
  bool _active = false;
  String _operation = '';
  String _phase = 'idle';
  String _taskId = '';
  String _currentName = '';
  int _processedBytes = 0;
  int _totalBytes = 0;
  double? _percent;
  double _speedBps = 0;
  int? _etaMs;
  int _outputBytes = 0;
  bool _cancelling = false;
  DateTime? _startedAt;

  bool get active => _active;
  bool get cancelling => _cancelling;
  String get operation => _operation;
  String get phase => _phase;
  String get currentName => _currentName;
  int get processedBytes => _processedBytes;
  int get totalBytes => _totalBytes;
  double? get percent => _percent;
  double get speedBps => _speedBps;
  int? get etaMs => _etaMs;
  int get outputBytes => _outputBytes;
  DateTime? get startedAt => _startedAt;
  bool get isCompress => _operation == 'compress';
  bool get isIndeterminate => _totalBytes <= 0 || _percent == null;
  double get progress => (_percent ?? (_totalBytes > 0 ? _processedBytes / _totalBytes : 0)).clamp(0.0, 1.0);

  String get phaseLabel {
    return switch (_phase) {
      'preparing' => '正在准备',
      'scanning' => '正在准备文件',
      'running' => _operation == 'compress' ? '正在压缩' : '正在解压',
      'finalizing' => '正在写入',
      'done' => '已完成',
      'cancelled' => '已取消',
      _ => '空闲',
    };
  }

  String _newTaskId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  void _begin(String taskId, String operation) {
    _active = true;
    _cancelling = false;
    _operation = operation;
    _phase = 'preparing';
    _taskId = taskId;
    _currentName = '';
    _processedBytes = 0;
    _totalBytes = 0;
    _percent = null;
    _speedBps = 0;
    _etaMs = null;
    _outputBytes = 0;
    _startedAt = DateTime.now();
    notifyListeners();
  }

  void _onProgress(Map<String, dynamic> event) {
    if (!_active || event['taskId'] != _taskId) return;
    _phase = event['phase'] as String? ?? _phase;
    _processedBytes = (event['processedBytes'] as num?)?.toInt() ?? _processedBytes;
    _totalBytes = (event['totalBytes'] as num?)?.toInt() ?? _totalBytes;
    _percent = (event['percent'] as num?)?.toDouble();
    _speedBps = (event['speedBps'] as num?)?.toDouble() ?? _speedBps;
    _etaMs = (event['etaMs'] as num?)?.toInt();
    _currentName = event['currentName'] as String? ?? _currentName;
    _outputBytes = (event['outputBytes'] as num?)?.toInt() ?? _outputBytes;
    notifyListeners();
  }

  Future<Map<String, dynamic>> compress({
    required List<String> inputUris,
    required CompressOptions options,
    String? outputTreeUri,
    String? outputName,
  }) async {
    if (_active) throw const NativeException('BUSY', '已有任务正在进行');
    final taskId = _newTaskId('c');
    _begin(taskId, 'compress');
    try {
      final result = await NativeService.instance.compress(
        inputUris: inputUris,
        options: options,
        taskId: taskId,
        outputTreeUri: outputTreeUri,
        outputName: outputName,
      );
      _phase = 'done';
      _percent = 1.0;
      _processedBytes = _totalBytes;
      _active = false;
      _cancelling = false;
      notifyListeners();
      return result;
    } on NativeException catch (e) {
      _active = false;
      _cancelling = false;
      _phase = e.isCancelled ? 'cancelled' : 'idle';
      notifyListeners();
      rethrow;
    } catch (e) {
      _active = false;
      _cancelling = false;
      _phase = 'idle';
      notifyListeners();
      throw NativeException('UNKNOWN', e.toString());
    }
  }

  Future<Map<String, dynamic>> extract({
    required List<String> archiveUris,
    required ExtractOptions options,
    String? outputTreeUri,
  }) async {
    if (_active) throw const NativeException('BUSY', '已有任务正在进行');
    final taskId = _newTaskId('e');
    _begin(taskId, 'extract');
    try {
      final result = await NativeService.instance.extract(
        archiveUris: archiveUris,
        options: options,
        taskId: taskId,
        outputTreeUri: outputTreeUri,
      );
      _phase = 'done';
      _percent = 1.0;
      _processedBytes = _totalBytes;
      _active = false;
      _cancelling = false;
      notifyListeners();
      return result;
    } on NativeException catch (e) {
      _active = false;
      _cancelling = false;
      _phase = e.isCancelled ? 'cancelled' : 'idle';
      notifyListeners();
      rethrow;
    } catch (e) {
      _active = false;
      _cancelling = false;
      _phase = 'idle';
      notifyListeners();
      throw NativeException('UNKNOWN', e.toString());
    }
  }

  Future<void> cancel() async {
    if (!_active || _cancelling) return;
    _cancelling = true;
    notifyListeners();
    await NativeService.instance.cancelTask();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
