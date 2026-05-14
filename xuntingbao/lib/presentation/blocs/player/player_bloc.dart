import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/media_item.dart';
import '../../../domain/entities/watch_record.dart';
import '../../../services/player/video_player_service.dart';
import '../../../services/sync/sync_service.dart';

part 'player_event.dart';
part 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final VideoPlayerService _videoPlayerService;
  final SyncService _syncService;
  final _uuid = const Uuid();

  StreamSubscription? _stateSubscription;
  Timer? _progressSaveTimer;

  PlayerBloc({
    VideoPlayerService? videoPlayerService,
    SyncService? syncService,
  })  : _videoPlayerService = videoPlayerService ?? VideoPlayerService(),
        _syncService = syncService ?? SyncService(),
        super(PlayerInitial()) {
    on<PlayerInitializeRequested>(_onInitialize);
    on<PlayerPlayRequested>(_onPlay);
    on<PlayerPauseRequested>(_onPause);
    on<PlayerSeekRequested>(_onSeek);
    on<PlayerSeekForwardRequested>(_onSeekForward);
    on<PlayerSeekBackwardRequested>(_onSeekBackward);
    on<PlayerVolumeChanged>(_onVolumeChanged);
    on<PlayerProgressUpdated>(_onProgressUpdated);
    on<PlayerCompleted>(_onCompleted);
    on<PlayerDisposeRequested>(_onDispose);

    _initStateListener();
  }

  VideoPlayerService get videoPlayerService => _videoPlayerService;

  void _initStateListener() {
    _stateSubscription = _videoPlayerService.stateStream.listen((playerState) {
      if (playerState.isPlaying) {
        add(PlayerProgressUpdated(playerState.position));
      }

      if (playerState.status == VideoPlayerStatus.completed) {
        add(PlayerCompleted());
      }
    });
  }

  Future<void> _onInitialize(
    PlayerInitializeRequested event,
    Emitter<PlayerState> emit,
  ) async {
    emit(PlayerLoading(video: event.video));

    try {
      final videoUrl = event.video.downloadUrl ??
          'https://example.com/video/${event.video.id}.mp4';

      await _videoPlayerService.initialize(videoUrl, media: event.video);

      final savedProgress = await _loadWatchProgress(event.video.id);
      if (savedProgress > 0) {
        await _videoPlayerService.seek(
          Duration(seconds: (savedProgress * 60).toInt()),
        );
      }

      emit(PlayerReady(
        video: event.video,
        position: _videoPlayerService.currentState.position,
        duration: _videoPlayerService.currentState.duration,
      ));
    } catch (e) {
      emit(PlayerError('播放器初始化失败: ${e.toString()}'));
    }
  }

  Future<void> _onPlay(
    PlayerPlayRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.play();
    _startProgressSaveTimer();

    emit(PlayerPlaying(
      video: state is PlayerReady
          ? (state as PlayerReady).video
          : (state as PlayerPlaying).video,
      position: _videoPlayerService.currentState.position,
      duration: _videoPlayerService.currentState.duration,
    ));
  }

  Future<void> _onPause(
    PlayerPauseRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.pause();
    _stopProgressSaveTimer();
    await _saveCurrentProgress();

    emit(PlayerPaused(
      video: state is PlayerReady
          ? (state as PlayerReady).video
          : (state as PlayerPaused).video,
      position: _videoPlayerService.currentState.position,
      duration: _videoPlayerService.currentState.duration,
    ));
  }

  Future<void> _onSeek(
    PlayerSeekRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.seek(event.position);

    final video = state is PlayerReady
        ? (state as PlayerReady).video
        : state is PlayerPlaying
            ? (state as PlayerPlaying).video
            : (state as PlayerPaused).video;

    if (_videoPlayerService.currentState.isPlaying) {
      emit(PlayerPlaying(
        video: video,
        position: event.position,
        duration: _videoPlayerService.currentState.duration,
      ));
    } else {
      emit(PlayerPaused(
        video: video,
        position: event.position,
        duration: _videoPlayerService.currentState.duration,
      ));
    }
  }

  Future<void> _onSeekForward(
    PlayerSeekForwardRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.seekForward(event.seconds);

    add(PlayerSeekRequested(_videoPlayerService.currentState.position));
  }

  Future<void> _onSeekBackward(
    PlayerSeekBackwardRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.seekBackward(event.seconds);

    add(PlayerSeekRequested(_videoPlayerService.currentState.position));
  }

  Future<void> _onVolumeChanged(
    PlayerVolumeChanged event,
    Emitter<PlayerState> emit,
  ) async {
    await _videoPlayerService.setVolume(event.volume);
  }

  Future<void> _onProgressUpdated(
    PlayerProgressUpdated event,
    Emitter<PlayerState> emit,
  ) async {
    if (state is PlayerPlaying) {
      emit(PlayerPlaying(
        video: (state as PlayerPlaying).video,
        position: event.position,
        duration: _videoPlayerService.currentState.duration,
      ));
    }
  }

  Future<void> _onCompleted(
    PlayerCompleted event,
    Emitter<PlayerState> emit,
  ) async {
    _stopProgressSaveTimer();

    final video = state is PlayerReady
        ? (state as PlayerReady).video
        : state is PlayerPlaying
            ? (state as PlayerPlaying).video
            : (state as PlayerPaused).video;

    final watchRecord = WatchRecord(
      id: _uuid.v4(),
      userId: 'current_user',
      videoId: video.id,
      progress: 1.0,
      durationWatched: video.duration ?? 0,
      lastPosition: video.duration ?? 0,
      status: WatchStatus.completed,
      startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      updatedAt: DateTime.now(),
      synced: false,
    );

    await _syncService.syncWatchRecord(watchRecord);

    emit(PlayerCompleted(video: video));
  }

  Future<void> _onDispose(
    PlayerDisposeRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _saveCurrentProgress();
    _stopProgressSaveTimer();
    await _videoPlayerService.dispose();
    emit(PlayerInitial());
  }

  void _startProgressSaveTimer() {
    _stopProgressSaveTimer();
    _progressSaveTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _saveCurrentProgress(),
    );
  }

  void _stopProgressSaveTimer() {
    _progressSaveTimer?.cancel();
    _progressSaveTimer = null;
  }

  Future<void> _saveCurrentProgress() async {
    if (state is! PlayerPlaying && state is! PlayerPaused) return;

    final video = state is PlayerReady
        ? (state as PlayerReady).video
        : state is PlayerPlaying
            ? (state as PlayerPlaying).video
            : (state as PlayerPaused).video;

    final currentState = _videoPlayerService.currentState;
    if (currentState.duration.inSeconds == 0) return;

    final progress = currentState.position.inSeconds /
        currentState.duration.inSeconds;

    final watchRecord = WatchRecord(
      id: _uuid.v4(),
      userId: 'current_user',
      videoId: video.id,
      progress: progress,
      durationWatched: currentState.position.inSeconds,
      lastPosition: currentState.position.inSeconds,
      status: progress >= 0.9 ? WatchStatus.completed : WatchStatus.watching,
      startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      updatedAt: DateTime.now(),
      synced: false,
    );

    await _syncService.syncWatchRecord(watchRecord);
  }

  Future<double> _loadWatchProgress(String videoId) async {
    return 0.0;
  }

  @override
  Future<void> close() {
    _stateSubscription?.cancel();
    _stopProgressSaveTimer();
    _videoPlayerService.close();
    return super.close();
  }
}
