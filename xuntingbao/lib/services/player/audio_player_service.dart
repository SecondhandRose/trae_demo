import 'dart:async';
import 'package:just_audio/just_audio.dart';
import '../../domain/entities/media_item.dart';

enum AudioPlayerStatus {
  idle,
  loading,
  ready,
  playing,
  paused,
  buffering,
  completed,
  error,
}

enum PlayMode {
  sequential,
  loop,
  shuffle,
  single,
}

class AudioPlayerState {
  final AudioPlayerStatus status;
  final Duration position;
  final Duration duration;
  final Duration buffered;
  final double volume;
  final PlayMode playMode;
  final String? errorMessage;

  const AudioPlayerState({
    this.status = AudioPlayerStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.buffered = Duration.zero,
    this.volume = 1.0,
    this.playMode = PlayMode.sequential,
    this.errorMessage,
  });

  bool get isPlaying => status == AudioPlayerStatus.playing;
  bool get isPaused => status == AudioPlayerStatus.paused;
  bool get isBuffering => status == AudioPlayerStatus.buffering;
  bool get hasError => status == AudioPlayerStatus.error;
  bool get isReady => status != AudioPlayerStatus.idle && status != AudioPlayerStatus.loading;

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  AudioPlayerState copyWith({
    AudioPlayerStatus? status,
    Duration? position,
    Duration? duration,
    Duration? buffered,
    double? volume,
    PlayMode? playMode,
    String? errorMessage,
  }) {
    return AudioPlayerState(
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      buffered: buffered ?? this.buffered,
      volume: volume ?? this.volume,
      playMode: playMode ?? this.playMode,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AudioItem {
  final MediaItem media;
  final String? downloadUrl;

  const AudioItem({
    required this.media,
    this.downloadUrl,
  });
}

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  final _stateController = StreamController<AudioPlayerState>.broadcast();
  Timer? _progressTimer;
  AudioPlayerState _currentState = const AudioPlayerState();

  List<AudioItem> _playlist = [];
  int _currentIndex = -1;
  Timer? _sleepTimer;

  Stream<AudioPlayerState> get stateStream => _stateController.stream;
  AudioPlayerState get currentState => _currentState;
  List<AudioItem> get playlist => List.unmodifiable(_playlist);
  int get currentIndex => _currentIndex;
  AudioItem? get currentItem => _currentIndex >= 0 && _currentIndex < _playlist.length
      ? _playlist[_currentIndex]
      : null;

  Future<void> initialize() async {
    _player.playerStateStream.listen(_onPlayerStateChanged);
    _player.positionStream.listen(_onPositionChanged);
    _player.durationStream.listen(_onDurationChanged);
    _player.processingStateStream.listen(_onProcessingStateChanged);

    _updateState(_currentState.copyWith(status: AudioPlayerStatus.ready));
  }

  Future<void> setPlaylist(List<AudioItem> items, {int startIndex = 0}) async {
    _playlist = List.from(items);
    _currentIndex = startIndex.clamp(0, items.length - 1);

    if (_playlist.isNotEmpty && _currentIndex >= 0) {
      await _loadAndPlay(_playlist[_currentIndex]);
    }
  }

  Future<void> addToPlaylist(AudioItem item) async {
    _playlist.add(item);
    if (_currentIndex < 0) {
      _currentIndex = 0;
      await _loadAndPlay(item);
    }
  }

  Future<void> removeFromPlaylist(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    _playlist.removeAt(index);

    if (index < _currentIndex) {
      _currentIndex--;
    } else if (index == _currentIndex) {
      if (_playlist.isNotEmpty) {
        _currentIndex = _currentIndex.clamp(0, _playlist.length - 1);
        await _loadAndPlay(_playlist[_currentIndex]);
      } else {
        _currentIndex = -1;
        await stop();
      }
    }
  }

  Future<void> clearPlaylist() async {
    await stop();
    _playlist.clear();
    _currentIndex = -1;
  }

  Future<void> play() async {
    if (_player.audioSource == null && _playlist.isNotEmpty) {
      await _loadAndPlay(_playlist[_currentIndex]);
    } else {
      await _player.play();
    }
    _startProgressTimer();
    _updateState(_currentState.copyWith(status: AudioPlayerStatus.playing));
  }

  Future<void> pause() async {
    await _player.pause();
    _stopProgressTimer();
    _updateState(_currentState.copyWith(status: AudioPlayerStatus.paused));
  }

  Future<void> stop() async {
    await _player.stop();
    _stopProgressTimer();
    _updateState(_currentState.copyWith(
      status: AudioPlayerStatus.idle,
      position: Duration.zero,
    ));
  }

  Future<void> playNext() async {
    if (_playlist.isEmpty) return;

    int nextIndex;
    switch (_currentState.playMode) {
      case PlayMode.sequential:
        nextIndex = _currentIndex + 1;
        if (nextIndex >= _playlist.length) {
          nextIndex = 0;
        }
        break;
      case PlayMode.shuffle:
        nextIndex = _generateShuffleIndex();
        break;
      case PlayMode.loop:
        nextIndex = (_currentIndex + 1) % _playlist.length;
        break;
      case PlayMode.single:
        nextIndex = _currentIndex;
        await seek(Duration.zero);
        await play();
        return;
    }

    _currentIndex = nextIndex;
    await _loadAndPlay(_playlist[_currentIndex]);
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty) return;

    if (_currentState.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    int prevIndex;
    switch (_currentState.playMode) {
      case PlayMode.sequential:
        prevIndex = _currentIndex - 1;
        if (prevIndex < 0) {
          prevIndex = _playlist.length - 1;
        }
        break;
      case PlayMode.shuffle:
        prevIndex = _generateShuffleIndex();
        break;
      case PlayMode.loop:
        prevIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
        break;
      case PlayMode.single:
        prevIndex = _currentIndex;
        break;
    }

    _currentIndex = prevIndex;
    await _loadAndPlay(_playlist[_currentIndex]);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
    _updateState(_currentState.copyWith(position: position));
  }

  Future<void> setVolume(double volume) async {
    final clampedVolume = volume.clamp(0.0, 1.0);
    await _player.setVolume(clampedVolume);
    _updateState(_currentState.copyWith(volume: clampedVolume));
  }

  Future<void> setPlayMode(PlayMode mode) async {
    _updateState(_currentState.copyWith(playMode: mode));

    switch (mode) {
      case PlayMode.loop:
        await _player.setLoopMode(LoopMode.all);
        break;
      case PlayMode.single:
        await _player.setLoopMode(LoopMode.one);
        break;
      default:
        await _player.setLoopMode(LoopMode.off);
    }
  }

  Future<void> setSleepTimer(Duration duration) async {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(duration, () async {
      await pause();
      _sleepTimer = null;
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
  }

  Future<void> _loadAndPlay(AudioItem item) async {
    _updateState(_currentState.copyWith(status: AudioPlayerStatus.loading));

    try {
      final url = item.downloadUrl ?? item.media.downloadUrl;
      if (url != null) {
        await _player.setUrl(url);
        await play();
      } else {
        throw Exception('No download URL available');
      }
    } catch (e) {
      _updateState(_currentState.copyWith(
        status: AudioPlayerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  int _generateShuffleIndex() {
    if (_playlist.length <= 1) return 0;
    int newIndex;
    do {
      newIndex = DateTime.now().microsecond % _playlist.length;
    } while (newIndex == _currentIndex);
    return newIndex;
  }

  void _onPlayerStateChanged(PlayerState state) {
    if (state.processingState == ProcessingState.completed) {
      _updateState(_currentState.copyWith(status: AudioPlayerStatus.completed));
      _stopProgressTimer();
      playNext();
    }
  }

  void _onPositionChanged(Duration position) {
    _updateState(_currentState.copyWith(position: position));
  }

  void _onDurationChanged(Duration? duration) {
    _updateState(_currentState.copyWith(
      duration: duration ?? Duration.zero,
    ));
  }

  void _onProcessingStateChanged(ProcessingState state) {
    switch (state) {
      case ProcessingState.loading:
        _updateState(_currentState.copyWith(status: AudioPlayerStatus.loading));
        break;
      case ProcessingState.buffering:
        _updateState(_currentState.copyWith(status: AudioPlayerStatus.buffering));
        break;
      case ProcessingState.ready:
        if (_currentState.status == AudioPlayerStatus.loading) {
          _updateState(_currentState.copyWith(status: AudioPlayerStatus.ready));
        }
        break;
      case ProcessingState.completed:
        _updateState(_currentState.copyWith(status: AudioPlayerStatus.completed));
        break;
      case ProcessingState.idle:
        break;
    }
  }

  void _startProgressTimer() {
    _stopProgressTimer();
  }

  void _stopProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _updateState(AudioPlayerState state) {
    _currentState = state;
    _stateController.add(state);
  }

  Future<void> dispose() async {
    _sleepTimer?.cancel();
    _stopProgressTimer();
    await _player.dispose();
    _stateController.close();
  }
}
