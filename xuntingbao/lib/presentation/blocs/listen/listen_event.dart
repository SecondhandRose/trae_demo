part of 'listen_bloc.dart';

abstract class ListenEvent extends Equatable {
  const ListenEvent();

  @override
  List<Object?> get props => [];
}

class ListenInitializeRequested extends ListenEvent {}

class ListenLoadRequested extends ListenEvent {}

class ListenPlayRequested extends ListenEvent {
  final MediaItem audio;

  const ListenPlayRequested({required this.audio});

  @override
  List<Object?> get props => [audio];
}

class ListenPauseRequested extends ListenEvent {}

class ListenStopRequested extends ListenEvent {}

class ListenPlayNextRequested extends ListenEvent {}

class ListenPlayPreviousRequested extends ListenEvent {}

class ListenSeekRequested extends ListenEvent {
  final Duration position;

  const ListenSeekRequested(this.position);

  @override
  List<Object?> get props => [position];
}

class ListenVolumeChanged extends ListenEvent {
  final double volume;

  const ListenVolumeChanged(this.volume);

  @override
  List<Object?> get props => [volume];
}

class ListenPlayModeChanged extends ListenEvent {
  final PlayMode mode;

  const ListenPlayModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}

class ListenProgressUpdated extends ListenEvent {
  final String audioId;
  final Duration position;

  const ListenProgressUpdated(this.audioId, this.position);

  @override
  List<Object?> get props => [audioId, position];
}

class ListenCompleteRequested extends ListenEvent {
  final String audioId;

  const ListenCompleteRequested(this.audioId);

  @override
  List<Object?> get props => [audioId];
}

class ListenAddToListRequested extends ListenEvent {
  final MediaItem audio;

  const ListenAddToListRequested({required this.audio});

  @override
  List<Object?> get props => [audio];
}

class ListenRemoveFromListRequested extends ListenEvent {
  final String audioId;

  const ListenRemoveFromListRequested({required this.audioId});

  @override
  List<Object?> get props => [audioId];
}

class ListenReorderRequested extends ListenEvent {
  final int oldIndex;
  final int newIndex;

  const ListenReorderRequested({required this.oldIndex, required this.newIndex});

  @override
  List<Object?> get props => [oldIndex, newIndex];
}
