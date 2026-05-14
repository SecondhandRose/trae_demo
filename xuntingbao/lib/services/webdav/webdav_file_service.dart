import 'dart:io';
import 'package:path/path.dart' as p;
import 'webdav_client.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/cloud_connection.dart';

class WebDAVFileService {
  final WebDAVClient _client;
  CloudConnection? _currentConnection;

  WebDAVFileService({WebDAVClient? client})
      : _client = client ?? WebDAVClient();

  Future<CloudConnection> connect({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final credentials = WebDAVCredentials(
      serverUrl: serverUrl,
      username: username,
      password: password,
    );

    await _client.connect(credentials);

    final connection = CloudConnection(
      id: 'webdav_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'current_user',
      type: CloudType.webdav,
      accessToken: '$username:$password',
      status: ConnectionStatus.active,
      extraData: {
        'serverUrl': serverUrl,
        'serverName': _extractServerName(serverUrl),
      },
      createdAt: DateTime.now(),
    );

    _currentConnection = connection;
    return connection;
  }

  String _extractServerName(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }

  Future<void> disconnect() async {
    await _client.disconnect();
    _currentConnection = null;
  }

  bool get isConnected => _client.isConnected;

  CloudConnection? get currentConnection => _currentConnection;

  Future<List<MediaItem>> listFiles(String folderPath, {int start = 0, int limit = 100}) async {
    final webDavFiles = await _client.listFiles(folderPath);

    return webDavFiles
        .skip(start)
        .take(limit)
        .map(_convertToMediaItem)
        .toList();
  }

  Future<List<MediaItem>> getRootFiles() async {
    return listFiles('/');
  }

  Future<MediaItem?> getFileInfo(String path) async {
    final file = await _client.getFileInfo(path);
    if (file == null) return null;
    return _convertToMediaItem(file);
  }

  Future<String> getDownloadUrl(String path) async {
    final file = await _client.getFileInfo(path);
    if (file == null) {
      throw Exception('File not found');
    }

    if (_currentConnection?.extraData?['serverUrl'] != null) {
      var baseUrl = _currentConnection!.extraData!['serverUrl'];
      if (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
      if (path.startsWith('/')) {
        path = path.substring(1);
      }
      return '$baseUrl/$path';
    }

    return path;
  }

  Future<Stream<List<int>>> downloadFile(String path) async {
    return _client.downloadFile(path);
  }

  Future<void> uploadFile(String path, List<int> data) async {
    await _client.uploadFile(path, data);
  }

  Future<bool> createFolder(String path) async {
    return _client.createDirectory(path);
  }

  Future<bool> deleteFile(String path) async {
    return _client.deleteFile(path);
  }

  Future<List<MediaItem>> searchFiles(String query, {int limit = 50}) async {
    final webDavFiles = await _client.search(query);
    return webDavFiles
        .take(limit)
        .map(_convertToMediaItem)
        .toList();
  }

  Future<MediaItem?> findAudioForVideo(MediaItem video) async {
    final parentPath = p.dirname(video.path);
    final videoNameWithoutExt = p.basenameWithoutExtension(video.name);

    final files = await listFiles(parentPath);

    final audioExtensions = ['mp3', 'm4a', 'wav', 'flac', 'aac'];
    for (final ext in audioExtensions) {
      final audioFile = files.firstWhere(
        (f) => f.isAudio && f.name == '$videoNameWithoutExt.$ext',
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
      if (file.isAudio && p.basenameWithoutExtension(file.name) == videoNameWithoutExt) {
        return file;
      }
    }

    return null;
  }

  MediaItem _convertToMediaItem(WebDAVFile file) {
    return MediaItem(
      id: file.path,
      name: file.name,
      path: file.path,
      cloudFileId: file.path,
      type: file.isDirectory
          ? MediaType.folder
          : (file.isVideo
              ? MediaType.video
              : (file.isAudio ? MediaType.audio : MediaType.unknown)),
      size: file.size,
      mimeType: file.mimeType,
      modified: file.modified,
      createdAt: file.modified ?? DateTime.now(),
    );
  }

  void dispose() {
    _client.dispose();
  }
}
