import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/media_item.dart';
import '../../../domain/entities/listen_record.dart';
import '../../../services/player/audio_player_service.dart';
import '../../../services/sync/sync_service.dart';

part 'listen_event.dart';
part 'listen_state.dart';

class ListenBloc extends Bloc<ListenEvent, ListenState> {
  final AudioPlayerService _audioPlayerService;
  final SyncService _syncService;
  final _uuid = const Uuid();

  StreamSubscription? _stateSubscription;
  final Map<String, ListenRecord> _listenRecords = {};

  ListenBloc({
    AudioPlayerService? audioPlayerService,
    SyncService? syncService,
  })  : _audioPlayerService = audioPlayerService ?? AudioPlayerService(),
        _syncService = syncService ?? SyncService(),
        super(ListenInitial()) {
    on<ListenInitializeRequested>(_onInitialize);
    on<ListenLoadRequested>(_onLoad);
    on<ListenPlayRequested>(_onPlay);
    on<ListenPauseRequested>(_onPause);
    on<ListenStopRequested>(_onStop);
    on<ListenPlayNextRequested>(_onPlayNext);
    on<ListenPlayPreviousRequested>(_onPlayPrevious);
    on<ListenSeekRequested>(_onSeek);
    on<ListenVolumeChanged>(_onVolumeChanged);
    on<ListenPlayModeChanged>(_onPlayModeChanged);
    on<ListenProgressUpdated>(_onProgressUpdated);
    on<ListenCompleteRequested>(_onComplete);
    on<ListenAddToListRequested>(_onAddToList);
    on<ListenRemoveFromListRequested>(_onRemoveFromList);
    on<ListenReorderRequested>(_onReorder);

    _initStateListener();
  }

  AudioPlayerService get audioPlayerService => _audioPlayerService;
  Map<String, ListenRecord> get listenRecords => Map.unmodifiable(_listenRecords);

  void _initStateListener() {
    _stateSubscription = _audioPlayerService.stateStream.listen((audioState) {
      if (audioState.isPlaying) {
        final currentItem = _audioPlayerService.currentItem;
        if (currentItem != null) {
          add(ListenProgressUpdated(
            currentItem.media.id,
            audioState.position,
          ));
        }
      }

      if (audioState.status == AudioPlayerStatus.completed) {
        final currentItem = _audioPlayerService.currentItem;
        if (currentItem != null) {
          add(ListenCompleteRequested(currentItem.media.id));
        }
      }
    });
  }

  Future<void> _onInitialize(
    ListenInitializeRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.initialize();
    emit(ListenLoaded(
      pendingList: const [],
      completedList: const [],
    ));
  }

  Future<void> _onLoad(
    ListenLoadRequested event,
    Emitter<ListenState> emit,
  ) async {
    emit(ListenLoading());

    try {
      final pendingAudios = await _loadPendingAudios();
      final completedAudios = await _loadCompletedAudios();

      emit(ListenLoaded(
        pendingList: pendingAudios,
        completedList: completedAudios,
      ));
    } catch (e) {
      emit(ListenError('加载熏听列表失败: ${e.toString()}'));
    }
  }

  Future<void> _onPlay(
    ListenPlayRequested event,
    Emitter<ListenState> emit,
  ) async {
    try {
      final audioItems = _audioPlayerService.playlist
          .map((item) => AudioItem(
                media: item.media,
                downloadUrl: item.downloadUrl,
              ))
          .toList();

      if (audioItems.isEmpty) {
        emit(ListenError('播放列表为空'));
        return;
      }

      final startIndex = audioItems.indexWhere((a) => a.media.id == event.audio.id);
      await _audioPlayerService.setPlaylist(
        audioItems,
        startIndex: startIndex >= 0 ? startIndex : 0,
      );
      await _audioPlayerService.play();

      final record = _listenRecords[event.audio.id] ??
          ListenRecord(
            id: _uuid.v4(),
            userId: 'current_user',
            audioId: event.audio.id,
            status: ListenStatus.listening,
            listenedDuration: 0,
            createdAt: DateTime.now(),
            synced: false,
          );

      _listenRecords[event.audio.id] = record.copyWith(
        status: ListenStatus.listening,
      );

      emit(ListenPlaying(
        currentAudio: event.audio,
        playlist: _audioPlayerService.playlist.map((a) => a.media).toList(),
        currentIndex: _audioPlayerService.currentIndex,
        position: _audioPlayerService.currentState.position,
        duration: _audioPlayerService.currentState.duration,
      ));
    } catch (e) {
      emit(ListenError('播放失败: ${e.toString()}'));
    }
  }

  Future<void> _onPause(
    ListenPauseRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.pause();

    final currentItem = _audioPlayerService.currentItem;
    if (currentItem != null) {
      emit(ListenPaused(
        currentAudio: currentItem.media,
        playlist: _audioPlayerService.playlist.map((a) => a.media).toList(),
        currentIndex: _audioPlayerService.currentIndex,
        position: _audioPlayerService.currentState.position,
        duration: _audioPlayerService.currentState.duration,
      ));
    }
  }

  Future<void> _onStop(
    ListenStopRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.stop();
    emit(ListenLoaded(
      pendingList: _getPendingList(),
      completedList: _getCompletedList(),
    ));
  }

  Future<void> _onPlayNext(
    ListenPlayNextRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.playNext();

    final currentItem = _audioPlayerService.currentItem;
    if (currentItem != null) {
      emit(ListenPlaying(
        currentAudio: currentItem.media,
        playlist: _audioPlayerService.playlist.map((a) => a.media).toList(),
        currentIndex: _audioPlayerService.currentIndex,
        position: _audioPlayerService.currentState.position,
        duration: _audioPlayerService.currentState.duration,
      ));
    }
  }

  Future<void> _onPlayPrevious(
    ListenPlayPreviousRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.playPrevious();

    final currentItem = _audioPlayerService.currentItem;
    if (currentItem != null) {
      emit(ListenPlaying(
        currentAudio: currentItem.media,
        playlist: _audioPlayerService.playlist.map((a) => a.media).toList(),
        currentIndex: _audioPlayerService.currentIndex,
        position: _audioPlayerService.currentState.position,
        duration: _audioPlayerService.currentState.duration,
      ));
    }
  }

  Future<void> _onSeek(
    ListenSeekRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.seek(event.position);
  }

  Future<void> _onVolumeChanged(
    ListenVolumeChanged event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.setVolume(event.volume);
  }

  Future<void> _onPlayModeChanged(
    ListenPlayModeChanged event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.setPlayMode(event.mode);
  }

  Future<void> _onProgressUpdated(
    ListenProgressUpdated event,
    Emitter<ListenState> emit,
  ) async {
    final record = _listenRecords[event.audioId];
    if (record != null) {
      _listenRecords[event.audioId] = record.copyWith(
        listenedDuration: event.position.inSeconds,
      );
    }
  }

  Future<void> _onComplete(
    ListenCompleteRequested event,
    Emitter<ListenState> emit,
  ) async {
    final record = _listenRecords[event.audioId] ??
        ListenRecord(
          id: _uuid.v4(),
          userId: 'current_user',
          audioId: event.audioId,
          status: ListenStatus.listening,
          listenedDuration: 0,
          createdAt: DateTime.now(),
          synced: false,
        );

    final completedRecord = record.copyWith(
      status: ListenStatus.completed,
      completedAt: DateTime.now(),
    );

    _listenRecords[event.audioId] = completedRecord;
    await _syncService.syncListenRecord(completedRecord);

    emit(ListenLoaded(
      pendingList: _getPendingList(),
      completedList: _getCompletedList(),
    ));
  }

  Future<void> _onAddToList(
    ListenAddToListRequested event,
    Emitter<ListenState> emit,
  ) async {
    await _audioPlayerService.addToPlaylist(AudioItem(
      media: event.audio,
      downloadUrl: event.audio.downloadUrl,
    ));

    _listenRecords[event.audio.id] = ListenRecord(
      id: _uuid.v4(),
      userId: 'current_user',
      audioId: event.audio.id,
      status: ListenStatus.pending,
      listenedDuration: 0,
      createdAt: DateTime.now(),
      synced: false,
    );

    if (state is ListenLoaded) {
      final loadedState = state as ListenLoaded;
      emit(ListenLoaded(
        pendingList: [...loadedState.pendingList, event.audio],
        completedList: loadedState.completedList,
      ));
    }
  }

  Future<void> _onRemoveFromList(
    ListenRemoveFromListRequested event,
    Emitter<ListenState> emit,
  ) async {
    final index = _audioPlayerService.playlist
        .indexWhere((a) => a.media.id == event.audioId);

    if (index >= 0) {
      await _audioPlayerService.removeFromPlaylist(index);
    }

    _listenRecords.remove(event.audioId);

    if (state is ListenLoaded) {
      final loadedState = state as ListenLoaded;
      emit(ListenLoaded(
        pendingList: loadedState.pendingList
            .where((a) => a.id != event.audioId)
            .toList(),
        completedList: loadedState.completedList
            .where((a) => a.id != event.audioId)
            .toList(),
      ));
    }
  }

  Future<void> _onReorder(
    ListenReorderRequested event,
    Emitter<ListenState> emit,
  ) async {
  }

  List<MediaItem> _getPendingList() {
    return _listenRecords.entries
        .where((e) => e.value.status != ListenStatus.completed)
        .map((e) {
      final audioItem = _audioPlayerService.playlist
          .firstWhere((a) => a.media.id == e.key, orElse: () => AudioItem(media: MediaItem(
            id: e.key,
            name: 'Unknown',
            path: '',
            cloudFileId: '',
            type: MediaType.audio,
            size: 0,
            createdAt: DateTime.now(),
          )));
      return audioItem.media;
    }).toList();
  }

  List<MediaItem> _getCompletedList() {
    return _listenRecords.entries
        .where((e) => e.value.status == ListenStatus.completed)
        .map((e) {
      final audioItem = _audioPlayerService.playlist
          .firstWhere((a) => a.media.id == e.key, orElse: () => AudioItem(media: MediaItem(
            id: e.key,
            name: 'Unknown',
            path: '',
            cloudFileId: '',
            type: MediaType.audio,
            size: 0,
            createdAt: DateTime.now(),
          )));
      return audioItem.media;
    }).toList();
  }

  Future<List<MediaItem>> _loadPendingAudios() async {
    return [];
  }

  Future<List<MediaItem>> _loadCompletedAudios() async {
    return [];
  }

  @override
  Future<void> close() {
    _stateSubscription?.cancel();
    _audioPlayerService.dispose();
    return super.close();
  }
}
