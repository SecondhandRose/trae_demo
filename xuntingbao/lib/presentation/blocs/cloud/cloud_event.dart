part of 'cloud_bloc.dart';

abstract class CloudEvent extends Equatable {
  const CloudEvent();

  @override
  List<Object?> get props => [];
}

class CloudLoadFilesRequested extends CloudEvent {
  final String? folderId;

  const CloudLoadFilesRequested({this.folderId});

  @override
  List<Object?> get props => [folderId];
}

class CloudNavigateToFolder extends CloudEvent {
  final String folderId;

  const CloudNavigateToFolder({required this.folderId});

  @override
  List<Object?> get props => [folderId];
}

class CloudNavigateBack extends CloudEvent {}

class CloudRefreshRequested extends CloudEvent {}

class CloudSearchRequested extends CloudEvent {
  final String query;

  const CloudSearchRequested({required this.query});

  @override
  List<Object?> get props => [query];
}

class CloudClearSearch extends CloudEvent {}
