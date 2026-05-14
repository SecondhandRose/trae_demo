import 'baidu_auth_service.dart';
import 'baidu_file_service.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/cloud_connection.dart';

class BaiduPanService {
  final BaiduAuthService _authService;
  final BaiduFileService _fileService;

  CloudConnection? _currentConnection;

  BaiduPanService({
    BaiduAuthService? authService,
    BaiduFileService? fileService,
  })  : _authService = authService ?? BaiduAuthService(),
        _fileService = fileService ?? BaiduFileService();

  String get authUrl => _authService.generateAuthUrl();

  bool get isConnected => _currentConnection?.isActive ?? false;

  CloudConnection? get currentConnection => _currentConnection;

  Future<CloudConnection> authorize(String authCode) async {
    final tokenData = await _authService.exchangeCodeForToken(authCode);

    final connection = CloudConnection(
      id: 'baidu_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'current_user',
      type: CloudType.baiduPan,
      accessToken: tokenData['access_token'],
      refreshToken: tokenData['refresh_token'],
      tokenExpiry: _authService.calculateExpiryTime(tokenData['expires_in']),
      status: ConnectionStatus.active,
      createdAt: DateTime.now(),
      lastSync: null,
    );

    _currentConnection = connection;
    _fileService.setAccessToken(connection.accessToken!);

    return connection;
  }

  Future<CloudConnection> refreshTokenIfNeeded() async {
    if (_currentConnection == null) {
      throw Exception('No active connection');
    }

    if (_currentConnection!.refreshToken == null) {
      throw Exception('No refresh token available');
    }

    final tokenData = await _authService.refreshAccessToken(
      _currentConnection!.refreshToken!,
    );

    final updatedConnection = _currentConnection!.copyWith(
      accessToken: tokenData['access_token'],
      refreshToken: tokenData['refresh_token'],
      tokenExpiry: _authService.calculateExpiryTime(tokenData['expires_in']),
      status: ConnectionStatus.active,
    );

    _currentConnection = updatedConnection;
    _fileService.setAccessToken(updatedConnection.accessToken!);

    return updatedConnection;
  }

  Future<void> disconnect() async {
    _currentConnection = null;
  }

  Future<List<MediaItem>> listFiles(String folderId, {int start = 0, int limit = 100}) async {
    await _ensureConnected();
    return _fileService.listFiles(folderId, start: start, limit: limit);
  }

  Future<List<MediaItem>> getRootFiles() async {
    return listFiles('0');
  }

  Future<String> getDownloadUrl(String fileId) async {
    await _ensureConnected();
    return _fileService.getDownloadUrl(fileId);
  }

  Future<String> getThumbnailUrl(String fileId) async {
    await _ensureConnected();
    return _fileService.getThumbnailUrl(fileId);
  }

  Future<List<MediaItem>> searchFiles(String query, {int limit = 50}) async {
    await _ensureConnected();
    return _fileService.searchFiles(query, limit: limit);
  }

  Future<MediaItem?> findAudioForVideo(MediaItem video) async {
    await _ensureConnected();

    final parentPath = video.path.substring(0, video.path.lastIndexOf('/'));
    final videoNameWithoutExt = video.name.substring(0, video.name.lastIndexOf('.'));

    final files = await _fileService.listFiles(video.parentFolderId ?? '0');

    final audioExtensions = ['mp3', 'm4a', 'wav', 'flac', 'aac'];
    for (final ext in audioExtensions) {
      final audioFile = files.firstWhere(
        (f) =>
            f.isAudio &&
            f.name == '$videoNameWithoutExt.$ext',
        orElse: () => MediaItem(
          id: '',
          name: '',
          path: '',
          cloudFileId: '',
          type: MediaType.unknown,
          size: 0,
          createdAt: DateTime.now(),
        ),
      );
      if (audioFile.id.isNotEmpty) {
        return audioFile;
      }
    }

    for (final file in files) {
      if (file.isAudio && file.name.contains(videoNameWithoutExt)) {
        return file;
      }
    }

    return null;
  }

  Future<List<MediaItem>> getVideosWithAudios() async {
    await _ensureConnected();

    final videos = await getRootFiles();
    final videoList = videos.where((f) => f.isVideo).toList();

    for (var video in videoList) {
      final audio = await findAudioForVideo(video);
      if (audio != null) {
        video = video.copyWith(
          downloadUrl: audio.downloadUrl,
          thumbnailUrl: audio.thumbnailUrl,
        );
      }
    }

    return videoList;
  }

  Future<void> _ensureConnected() async {
    if (!isConnected) {
      throw Exception('Not connected to Baidu Pan');
    }

    if (_authService.isTokenExpired(_currentConnection?.tokenExpiry)) {
      await refreshTokenIfNeeded();
    }
  }

  void setConnection(CloudConnection connection) {
    _currentConnection = connection;
    if (connection.accessToken != null) {
      _fileService.setAccessToken(connection.accessToken!);
    }
  }
}
