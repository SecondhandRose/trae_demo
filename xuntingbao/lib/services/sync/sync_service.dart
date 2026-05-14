import 'dart:async';
import 'package:uuid/uuid.dart';
import '../domain/entities/watch_record.dart';
import '../domain/entities/listen_record.dart';
import '../domain/entities/media_item.dart';
import 'player/video_player_service.dart';
import 'player/audio_player_service.dart';

enum SyncStatus {
  idle,
  syncing,
  completed,
  failed,
  offline,
}

class SyncState {
  final SyncStatus status;
  final double progress;
  final String currentTask;
  final DateTime? lastSyncTime;
  final int pendingCount;
  final String? errorMessage;

  const SyncState({
    this.status = SyncStatus.idle,
    this.progress = 0.0,
    this.currentTask = '',
    this.lastSyncTime,
    this.pendingCount = 0,
    this.errorMessage,
  });

  bool get isSyncing => status == SyncStatus.syncing;
  bool get hasError => status == SyncStatus.failed;
  bool get isOffline => status == SyncStatus.offline;

  SyncState copyWith({
    SyncStatus? status,
    double? progress,
    String? currentTask,
    DateTime? lastSyncTime,
    int? pendingCount,
    String? errorMessage,
  }) {
    return SyncState(
      status: status ?? this.status,
      progress: progress ?? this.progress,
      currentTask: currentTask ?? this.currentTask,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      pendingCount: pendingCount ?? this.pendingCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SyncItem {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final bool synced;

  const SyncItem({
    required this.id,
    required this.type,
    required this.data,
    required this.createdAt,
    this.synced = false,
  });
}

class OfflineOperation {
  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int retryCount;

  const OfflineOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
  });

  OfflineOperation copyWith({
    String? id,
    String? type,
    Map<String, dynamic>? payload,
    DateTime? createdAt,
    int? retryCount,
  }) {
    return OfflineOperation(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}

class SyncService {
  final _uuid = const Uuid();
  final _stateController = StreamController<SyncState>.broadcast();
  Timer? _syncTimer;

  final List<OfflineOperation> _offlineQueue = [];
  final List<SyncItem> _syncItems = [];

  SyncState _currentState = const SyncState();

  Stream<SyncState> get stateStream => _stateController.stream;
  SyncState get currentState => _currentState;
  List<OfflineOperation> get pendingOperations => List.unmodifiable(_offlineQueue);

  Future<void> initialize() async {
    _updateState(_currentState.copyWith(
      status: SyncStatus.idle,
      lastSyncTime: DateTime.now(),
    ));

    _startAutoSync();
  }

  void _startAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => syncAll(),
    );
  }

  Future<void> syncAll() async {
    if (_currentState.status == SyncStatus.syncing) return;

    _updateState(_currentState.copyWith(
      status: SyncStatus.syncing,
      progress: 0.0,
      currentTask: '准备同步...',
    ));

    try {
      await _processOfflineQueue();

      _updateState(_currentState.copyWith(
        status: SyncStatus.completed,
        progress: 1.0,
        lastSyncTime: DateTime.now(),
        pendingCount: _offlineQueue.length,
      ));
    } catch (e) {
      _updateState(_currentState.copyWith(
        status: SyncStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> syncWatchRecord(WatchRecord record) async {
    final syncItem = SyncItem(
      id: record.id,
      type: 'watch_record',
      data: record.toJson(),
      createdAt: DateTime.now(),
      synced: false,
    );

    _syncItems.add(syncItem);

    try {
      _updateState(_currentState.copyWith(
        status: SyncStatus.syncing,
        currentTask: '同步观看记录...',
      ));

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _syncItems.indexWhere((item) => item.id == record.id);
      if (index >= 0) {
        _syncItems[index] = SyncItem(
          id: record.id,
          type: 'watch_record',
          data: record.toJson(),
          createdAt: _syncItems[index].createdAt,
          synced: true,
        );
      }
    } catch (e) {
      await queueOfflineOperation(OfflineOperation(
        id: _uuid.v4(),
        type: 'watch_record',
        payload: record.toJson(),
        createdAt: DateTime.now(),
      ));

      _updateState(_currentState.copyWith(
        status: SyncStatus.offline,
        pendingCount: _offlineQueue.length,
      ));
    }
  }

  Future<void> syncListenRecord(ListenRecord record) async {
    final syncItem = SyncItem(
      id: record.id,
      type: 'listen_record',
      data: record.toJson(),
      createdAt: DateTime.now(),
      synced: false,
    );

    _syncItems.add(syncItem);

    try {
      _updateState(_currentState.copyWith(
        status: SyncStatus.syncing,
        currentTask: '同步熏听记录...',
      ));

      await Future.delayed(const Duration(milliseconds: 300));

      final index = _syncItems.indexWhere((item) => item.id == record.id);
      if (index >= 0) {
        _syncItems[index] = SyncItem(
          id: record.id,
          type: 'listen_record',
          data: record.toJson(),
          createdAt: _syncItems[index].createdAt,
          synced: true,
        );
      }
    } catch (e) {
      await queueOfflineOperation(OfflineOperation(
        id: _uuid.v4(),
        type: 'listen_record',
        payload: record.toJson(),
        createdAt: DateTime.now(),
      ));

      _updateState(_currentState.copyWith(
        status: SyncStatus.offline,
        pendingCount: _offlineQueue.length,
      ));
    }
  }

  Future<void> queueOfflineOperation(OfflineOperation operation) async {
    _offlineQueue.add(operation);
    _updateState(_currentState.copyWith(
      pendingCount: _offlineQueue.length,
    ));
  }

  Future<void> _processOfflineQueue() async {
    if (_offlineQueue.isEmpty) return;

    _updateState(_currentState.copyWith(
      currentTask: '处理离线队列...',
      progress: 0.0,
    ));

    final operationsToProcess = List<OfflineOperation>.from(_offlineQueue);

    for (var i = 0; i < operationsToProcess.length; i++) {
      final operation = operationsToProcess[i];

      try {
        await _processOperation(operation);
        _offlineQueue.remove(operation);

        _updateState(_currentState.copyWith(
          progress: (i + 1) / operationsToProcess.length,
          pendingCount: _offlineQueue.length,
        ));
      } catch (e) {
        if (operation.retryCount < 3) {
          final index = _offlineQueue.indexOf(operation);
          if (index >= 0) {
            _offlineQueue[index] = operation.copyWith(
              retryCount: operation.retryCount + 1,
            );
          }
        }
      }
    }
  }

  Future<void> _processOperation(OfflineOperation operation) async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<List<SyncItem>> getUnsyncedItems() async {
    return _syncItems.where((item) => !item.synced).toList();
  }

  Future<void> clearSyncedItems() async {
    _syncItems.removeWhere((item) => item.synced);
  }

  void _updateState(SyncState state) {
    _currentState = state;
    _stateController.add(state);
  }

  void dispose() {
    _syncTimer?.cancel();
    _stateController.close();
  }
}
