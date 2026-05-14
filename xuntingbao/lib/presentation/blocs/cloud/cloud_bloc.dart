import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/media_item.dart';
import '../../../services/baidu_pan/baidu_pan.dart';
import '../../../services/webdav/webdav.dart';

part 'cloud_event.dart';
part 'cloud_state.dart';

class CloudBloc extends Bloc<CloudEvent, CloudState> {
  final BaiduPanService? _baiduPanService;
  final WebDAVFileService? _webdavService;

  List<MediaItem> _allFiles = [];
  List<MediaItem> _currentFiles = [];
  String _currentPath = '';
  final List<String> _pathHistory = [];

  CloudBloc({
    BaiduPanService? baiduPanService,
    WebDAVFileService? webdavService,
  })  : _baiduPanService = baiduPanService,
        _webdavService = webdavService,
        super(CloudInitial()) {
    on<CloudLoadFilesRequested>(_onLoadFiles);
    on<CloudNavigateToFolder>(_onNavigateToFolder);
    on<CloudNavigateBack>(_onNavigateBack);
    on<CloudRefreshRequested>(_onRefresh);
    on<CloudSearchRequested>(_onSearch);
    on<CloudClearSearch>(_onClearSearch);
  }

  List<MediaItem> get currentFiles => List.unmodifiable(_currentFiles);
  String get currentPath => _currentPath;
  List<MediaItem> get videoFiles => _allFiles.where((f) => f.isVideo).toList();
  List<MediaItem> get audioFiles => _allFiles.where((f) => f.isAudio).toList();

  Future<void> _onLoadFiles(
    CloudLoadFilesRequested event,
    Emitter<CloudState> emit,
  ) async {
    emit(CloudLoading());

    try {
      final folderId = event.folderId ?? '0';
      List<MediaItem> files;

      if (_baiduPanService?.isConnected ?? false) {
        files = await _baiduPanService!.listFiles(folderId);
      } else if (_webdavService?.isConnected ?? false) {
        files = await _webdavService!.listFiles(folderId);
      } else {
        files = _generateMockFiles(folderId);
      }

      _allFiles.addAll(files);
      _currentFiles = files;
      _currentPath = folderId;

      emit(CloudLoaded(
        files: files.where((f) => f.isVideo || f.isAudio).toList(),
        folders: files.where((f) => f.isFolder).toList(),
        currentPath: _currentPath,
      ));
    } catch (e) {
      emit(CloudError('加载文件失败: ${e.toString()}'));
    }
  }

  Future<void> _onNavigateToFolder(
    CloudNavigateToFolder event,
    Emitter<CloudState> emit,
  ) async {
    if (state is CloudLoaded) {
      _pathHistory.add(_currentPath);
    }

    add(CloudLoadFilesRequested(folderId: event.folderId));
  }

  Future<void> _onNavigateBack(
    CloudNavigateBack event,
    Emitter<CloudState> emit,
  ) async {
    if (_pathHistory.isNotEmpty) {
      final previousPath = _pathHistory.removeLast();
      add(CloudLoadFilesRequested(folderId: previousPath));
    } else if (_currentPath != '0') {
      add(CloudLoadFilesRequested(folderId: '0'));
    }
  }

  Future<void> _onRefresh(
    CloudRefreshRequested event,
    Emitter<CloudState> emit,
  ) async {
    _allFiles.clear();
    add(CloudLoadFilesRequested(folderId: _currentPath));
  }

  Future<void> _onSearch(
    CloudSearchRequested event,
    Emitter<CloudState> emit,
  ) async {
    emit(CloudLoading());

    try {
      List<MediaItem> results;

      if (_baiduPanService?.isConnected ?? false) {
        results = await _baiduPanService!.searchFiles(event.query);
      } else if (_webdavService?.isConnected ?? false) {
        results = await _webdavService!.searchFiles(event.query);
      } else {
        results = _allFiles
            .where((f) => f.name.toLowerCase().contains(event.query.toLowerCase()))
            .toList();
      }

      emit(CloudLoaded(
        files: results.where((f) => f.isVideo || f.isAudio).toList(),
        folders: results.where((f) => f.isFolder).toList(),
        currentPath: _currentPath,
        isSearchResult: true,
      ));
    } catch (e) {
      emit(CloudError('搜索失败: ${e.toString()}'));
    }
  }

  Future<void> _onClearSearch(
    CloudClearSearch event,
    Emitter<CloudState> emit,
  ) async {
    add(CloudLoadFilesRequested(folderId: _currentPath));
  }

  List<MediaItem> _generateMockFiles(String folderId) {
    if (folderId == '0' || folderId.isEmpty) {
      return [
        MediaItem(
          id: 'folder_1',
          name: '英语启蒙',
          path: '/英语启蒙',
          cloudFileId: 'folder_1',
          type: MediaType.folder,
          size: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        MediaItem(
          id: 'folder_2',
          name: 'Peppa Pig',
          path: '/Peppa Pig',
          cloudFileId: 'folder_2',
          type: MediaType.folder,
          size: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 20)),
        ),
        MediaItem(
          id: 'folder_3',
          name: 'BBC自然拼读',
          path: '/BBC自然拼读',
          cloudFileId: 'folder_3',
          type: MediaType.folder,
          size: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
        ),
        MediaItem(
          id: 'video_1',
          name: 'Lesson 1 - Hello.mp4',
          path: '/英语启蒙/Lesson 1 - Hello.mp4',
          cloudFileId: 'video_1',
          type: MediaType.video,
          size: 256 * 1024 * 1024,
          duration: 1800,
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
        MediaItem(
          id: 'video_2',
          name: 'Lesson 2 - Numbers.mp4',
          path: '/英语启蒙/Lesson 2 - Numbers.mp4',
          cloudFileId: 'video_2',
          type: MediaType.video,
          size: 198 * 1024 * 1024,
          duration: 1500,
          createdAt: DateTime.now().subtract(const Duration(days: 8)),
        ),
        MediaItem(
          id: 'video_3',
          name: 'Peppa S01E01.mp4',
          path: '/Peppa Pig/Peppa S01E01.mp4',
          cloudFileId: 'video_3',
          type: MediaType.video,
          size: 512 * 1024 * 1024,
          duration: 300,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ];
    }

    return [
      MediaItem(
        id: '${folderId}_video_1',
        name: 'Episode 1.mp4',
        path: '$folderId/Episode 1.mp4',
        cloudFileId: '${folderId}_video_1',
        type: MediaType.video,
        size: 512 * 1024 * 1024,
        duration: 1800,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      MediaItem(
        id: '${folderId}_audio_1',
        name: 'Episode 1.mp3',
        path: '$folderId/Episode 1.mp3',
        cloudFileId: '${folderId}_audio_1',
        type: MediaType.audio,
        size: 15 * 1024 * 1024,
        duration: 1800,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      MediaItem(
        id: '${folderId}_video_2',
        name: 'Episode 2.mp4',
        path: '$folderId/Episode 2.mp4',
        cloudFileId: '${folderId}_video_2',
        type: MediaType.video,
        size: 498 * 1024 * 1024,
        duration: 1750,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      MediaItem(
        id: '${folderId}_audio_2',
        name: 'Episode 2.mp3',
        path: '$folderId/Episode 2.mp3',
        cloudFileId: '${folderId}_audio_2',
        type: MediaType.audio,
        size: 14 * 1024 * 1024,
        duration: 1750,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }
}
