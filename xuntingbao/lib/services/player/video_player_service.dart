import 'dart:async';
import 'package:video_player/video_player.dart';
import '../../domain/entities/media_item.dart';

enum VideoPlayerStatus {
  idle,
  loading,
  ready,
  playing,
  paused,
  buffering,
  completed,
  error,
}

class VideoPlayerState {
  final VideoPlayerStatus status;
  final Duration position;
  final Duration duration;
  final Duration buffered;
  final double volume;
  final double playbackSpeed;
  final String? errorMessage;

  const VideoPlayerState({
    this.status = VideoPlayerStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffered = Duration.zero,
    this.volume = 1.0,
    this.playbackSpeed = 1.0,
    this.errorMessage,
  });

  bool get isPlaying => status == VideoPlayerStatus.playing;
  bool get isPaused => status == VideoPlayerStatus.paused;
  bool get isBuffering => status == VideoPlayerStatus.buffering;
  bool get hasError => status == VideoPlayerStatus.error;
  bool get isReady => status != VideoPlayerStatus.idle && status != VideoPlayerStatus.loading;

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  VideoPlayerState copyWith({
    VideoPlayerStatus? status,
    Duration? position,
    Duration? duration,
    Duration? buffered,
    double? volume,
    double? playbackSpeed,
    String? errorMessage,
  }) {
    return VideoPlayerState(
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      buffered: buffered ?? this.buffered,
      volume: volume ?? this.volume,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class VideoPlayerService {
  VideoPlayerController? _controller;
  final _stateController = StreamController<VideoPlayerState>.broadcast();
  Timer? _progressTimer;
  VideoPlayerState _currentState = const VideoPlayerState();
  MediaItem? _currentMedia;

  Stream<VideoPlayerState> get stateStream => _stateController.stream;
  VideoPlayerState get currentState => _currentState;
  MediaItem? get currentMedia => _currentMedia;
  bool get isInitialized => _controller != null;

  Future<void> initialize(String videoUrl, {MediaItem? media}) async {
    await dispose();

    _currentMedia = media;
    _updateState(_currentState.copyWith(status: VideoPlayerStatus.loading));

    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: false,
          allowBackgroundPlayback: false,
        ),
      );

      await _controller!.initialize();

      _controller!.addListener(_onControllerUpdate);

      _updateState(_currentState.copyWith(
        status: VideoPlayerStatus.ready,
        duration: _controller!.value.duration,
      ));
    } catch (e) {
      _updateState(_currentState.copyWith(
        status: VideoPlayerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> play() async {
    if (_controller == null) return;

    await _controller!.play();
    _startProgressTimer();
    _updateState(_currentState.copyWith(status: VideoPlayerStatus.playing));
  }

  Future<void> pause() async {
    if (_controller == null) return;

    await _controller!.pause();
    _stopProgressTimer();
    _updateState(_currentState.copyWith(status: VideoPlayerStatus.paused));
  }

  Future<void> stop() async {
    await pause();
    await seek(Duration.zero);
  }

  Future<void> seek(Duration position) async {
    if (_controller == null) return;

    await _controller!.seekTo(position);
    _updateState(_currentState.copyWith(position: position));
  }

  Future<void> seekForward(int seconds) async {
    final newPosition = _currentState.position + Duration(seconds: seconds);
    final clampedPosition = newPosition > _currentState.duration
        ? _currentState.duration
        : newPosition;
    await seek(clampedPosition);
  }

  Future<void> seekBackward(int seconds) async {
    final newPosition = _currentState.position - Duration(seconds: seconds);
    final clampedPosition = newPosition < Duration.zero
        ? Duration.zero
        : newPosition;
    await seek(clampedPosition);
  }

  Future<void> setVolume(double volume) async {
    if (_controller == null) return;

    final clampedVolume = volume.clamp(0.0, 1.0);
    await _controller!.setVolume(clampedVolume);
    _updateState(_currentState.copyWith(volume: clampedVolume));
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (_controller == null) return;

    final clampedSpeed = speed.clamp(0.5, 2.0);
    await _controller!.setPlaybackSpeed(clampedSpeed);
    _updateState(_currentState.copyWith(playbackSpeed: clampedSpeed));
  }

  void _onControllerUpdate() {
    if (_controller == null) return;

    final value = _controller!.value;

    if (value.hasError) {
      _updateState(_currentState.copyWith(
        status: VideoPlayerStatus.error,
        errorMessage: value.errorDescription,
      ));
      return;
    }

    if (value.position >= value.duration && value.duration > Duration.zero) {
      _updateState(_currentState.copyWith(
        status: VideoPlayerStatus.completed,
        position: value.position,
      ));
      _stopProgressTimer();
      return;
    }

    if (value.isBuffering) {
      _updateState(_currentState.copyWith(
        status: VideoPlayerStatus.buffering,
        position: value.position,
      ));
      return;
    }

    _updateState(_currentState.copyWith(
      position: value.position,
      duration: value.duration,
      buffered: value.buffered.isNotEmpty
          ? value.buffered.last.end
          : Duration.zero,
    ));
  }

  void _startProgressTimer() {
    _stopProgressTimer();
    _progressTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _updateState(_currentState.copyWith(
        position: _controller?.value.position ?? Duration.zero,
      )),
    );
  }

  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _updateState(VideoPlayerState state) {
    _currentState = state;
    _stateController.add(state);
  }

  Future<void> dispose() async {
    _stopProgressTimer();
    _controller?.removeListener(_onControllerUpdate);
    await _controller?.dispose();
    _controller = null;
    _currentMedia = null;
    _updateState(const VideoPlayerState());
  }

  void close() {
    dispose();
    _stateController.close();
  }
}
