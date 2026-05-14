part of 'player_bloc.dart';

abstract class PlayerState extends Equatable {
  const PlayerState();

  @override
  List<Object?> get props => [];
}

class PlayerInitial extends PlayerState {}

class PlayerLoading extends PlayerState {
  final MediaItem video;

  const PlayerLoading({required this.video});

  @override
  List<Object?> get props => [video];
}

class PlayerReady extends PlayerState {
  final MediaItem video;
  final Duration position;
  final Duration duration;

  const PlayerReady({
    required this.video,
    required this.position,
    required this.duration,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  @override
  List<Object?> get props => [video, position, duration];
}

class PlayerPlaying extends PlayerState {
  final MediaItem video;
  final Duration position;
  final Duration duration;

  const PlayerPlaying({
    required this.video,
    required this.position,
    required this.duration,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  @override
  List<Object?> get props => [video, position, duration];
}

class PlayerPaused extends PlayerState {
  final MediaItem video;
  final Duration position;
  final Duration duration;

  const PlayerPaused({
    required this.video,
    required this.position,
    required this.duration,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  @override
  List<Object?> get props => [video, position, duration];
}

class PlayerCompleted extends PlayerState {
  final MediaItem video;

  const PlayerCompleted({required this.video});

  @override
  List<Object?> get props => [video];
}

class PlayerError extends PlayerState {
  final String message;

  const PlayerError(this.message);

  @override
  List<Object?> get props => [message];
}
