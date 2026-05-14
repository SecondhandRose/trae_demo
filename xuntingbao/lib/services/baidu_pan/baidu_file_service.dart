import 'dart:convert';
import '../entities/media_item.dart';

class BaiduFileService {
  static const String _baseUrl = 'https://pan.baidu.com/rest/2.0/xpan/file';
  String? _accessToken;

  void setAccessToken(String token) {
    _accessToken = token;
  }

  Future<List<MediaItem>> listFiles(String folderId, {int start = 0, int limit = 100}) async {
    if (_accessToken == null) {
      throw Exception('Access token not set');
    }

    await Future.delayed(const Duration(milliseconds: 300));

    final mockData = _generateMockFiles(folderId);
    return mockData;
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
    ];
  }

  Future<String> getDownloadUrl(String fileId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    return 'https://example.com/download/$fileId';
  }

  Future<String> getThumbnailUrl(String fileId) async {
    await Future.delayed(const Duration(milliseconds: 100));

    return 'https://picsum.photos/seed/$fileId/320/180';
  }

  Future<List<MediaItem>> searchFiles(String query, {int limit = 50}) async {
    if (_accessToken == null) {
      throw Exception('Access token not set');
    }

    await Future.delayed(const Duration(milliseconds: 400));

    final allFiles = _generateMockFiles('0');
    return allFiles
        .where((file) =>
            file.name.toLowerCase().contains(query.toLowerCase()))
        .take(limit)
        .toList();
  }

  Future<Map<String, dynamic>> getFileInfo(String fileId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    return {
      'file_id': fileId,
      'size': 256 * 1024 * 1024,
      'duration': 1800,
      'mime_type': 'video/mp4',
    };
  }

  Future<bool> isFileAvailable(String fileId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return true;
  }
}
