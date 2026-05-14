part of 'cloud_bloc.dart';

abstract class CloudState extends Equatable {
  const CloudState();

  @override
  List<Object?> get props => [];
}

class CloudInitial extends CloudState {}

class CloudLoading extends CloudState {}

class CloudLoaded extends CloudState {
  final List<MediaItem> files;
  final List<MediaItem> folders;
  final String currentPath;
  final bool isSearchResult;

  const CloudLoaded({
    required this.files,
    required this.folders,
    required this.currentPath,
    this.isSearchResult = false,
  });

  List<MediaItem> get allItems => [...folders, ...files];

  @override
  List<Object?> get props => [files, folders, currentPath, isSearchResult];
}

class CloudError extends CloudState {
  final String message;

  const CloudError(this.message);

  @override
  List<Object?> get props => [message];
}
