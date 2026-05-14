part of 'player_bloc.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlayerInitializeRequested extends PlayerEvent {
  final MediaItem video;

  const PlayerInitializeRequested({required this.video});

  @override
  List<Object?> get props => [video];
}

class PlayerPlayRequested extends PlayerEvent {}

class PlayerPauseRequested extends PlayerEvent {}

class PlayerSeekRequested extends PlayerEvent {
  final Duration position;

  const PlayerSeekRequested(this.position);

  @override
  List<Object?> get props => [position];
}

class PlayerSeekForwardRequested extends PlayerEvent {
  final int seconds;

  const PlayerSeekForwardRequested({this.seconds = 10});

  @override
  List<Object?> get props => [seconds];
}

class PlayerSeekBackwardRequested extends PlayerEvent {
  final int seconds;

  const PlayerSeekBackwardRequested({this.seconds = 10});

  @override
  List<Object?> get props => [seconds];
}

class PlayerVolumeChanged extends PlayerEvent {
  final double volume;

  const PlayerVolumeChanged(this.volume);

  @override
  List<Object?> get props => [volume];
}

class PlayerProgressUpdated extends PlayerEvent {
  final Duration position;

  const PlayerProgressUpdated(this.position);

  @override
  List<Object?> get props => [position];
}

class PlayerCompleted extends PlayerEvent {}

class PlayerDisposeRequested extends PlayerEvent {}
