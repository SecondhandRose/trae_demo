part of 'listen_bloc.dart';

abstract class ListenState extends Equatable {
  const ListenState();

  @override
  List<Object?> get props => [];
}

class ListenInitial extends ListenState {}

class ListenLoading extends ListenState {}

class ListenLoaded extends ListenState {
  final List<MediaItem> pendingList;
  final List<MediaItem> completedList;

  const ListenLoaded({
    required this.pendingList,
    required this.completedList,
  });

  int get totalCount => pendingList.length + completedList.length;

  @override
  List<Object?> get props => [pendingList, completedList];
}

class ListenPlaying extends ListenState {
  final MediaItem currentAudio;
  final List<MediaItem> playlist;
  final int currentIndex;
  final Duration position;
  final Duration duration;

  const ListenPlaying({
    required this.currentAudio,
    required this.playlist,
    required this.currentIndex,
    required this.position,
    required this.duration,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  bool get hasNext => currentIndex < playlist.length - 1;
  bool get hasPrevious => currentIndex > 0;

  @override
  List<Object?> get props => [
        currentAudio,
        playlist,
        currentIndex,
        position,
        duration,
      ];
}

class ListenPaused extends ListenState {
  final MediaItem currentAudio;
  final List<MediaItem> playlist;
  final int currentIndex;
  final Duration position;
  final Duration duration;

  const ListenPaused({
    required this.currentAudio,
    required this.playlist,
    required this.currentIndex,
    required this.position,
    required this.duration,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  @override
  List<Object?> get props => [
        currentAudio,
        playlist,
        currentIndex,
        position,
        duration,
      ];
}

class ListenError extends ListenState {
  final String message;

  const ListenError(this.message);

  @override
  List<Object?> get props => [message];
}
