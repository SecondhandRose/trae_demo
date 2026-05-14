import 'package:equatable/equatable.dart';

enum MediaType { video, audio, folder, unknown }

class MediaItem extends Equatable {
  final String id;
  final String name;
  final String path;
  final String cloudFileId;
  final MediaType type;
  final int size;
  final int? duration;
  final String? mimeType;
  final String? thumbnailUrl;
  final String? downloadUrl;
  final DateTime createdAt;
  final DateTime? lastAccessed;
  final String? parentFolderId;

  const MediaItem({
    required this.id,
    required this.name,
    required this.path,
    required this.cloudFileId,
    required this.type,
    required this.size,
    this.duration,
    this.mimeType,
    this.thumbnailUrl,
    this.downloadUrl,
    required this.createdAt,
    this.lastAccessed,
    this.parentFolderId,
  });

  bool get isVideo => type == MediaType.video;
  bool get isAudio => type == MediaType.audio;
  bool get isFolder => type == MediaType.folder;

  String get extension {
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String get formattedDuration {
    if (duration == null) return '';
    final hours = duration! ~/ 3600;
    final minutes = (duration! % 3600) ~/ 60;
    final seconds = duration! % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        name,
        path,
        cloudFileId,
        type,
        size,
        duration,
        mimeType,
        thumbnailUrl,
        downloadUrl,
        createdAt,
        lastAccessed,
        parentFolderId,
      ];

  MediaItem copyWith({
    String? id,
    String? name,
    String? path,
    String? cloudFileId,
    MediaType? type,
    int? size,
    int? duration,
    String? mimeType,
    String? thumbnailUrl,
    String? downloadUrl,
    DateTime? createdAt,
    DateTime? lastAccessed,
    String? parentFolderId,
  }) {
    return MediaItem(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      cloudFileId: cloudFileId ?? this.cloudFileId,
      type: type ?? this.type,
      size: size ?? this.size,
      duration: duration ?? this.duration,
      mimeType: mimeType ?? this.mimeType,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      createdAt: createdAt ?? this.createdAt,
      lastAccessed: lastAccessed ?? this.lastAccessed,
      parentFolderId: parentFolderId ?? this.parentFolderId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'cloud_file_id': cloudFileId,
      'type': type.name,
      'size': size,
      'duration': duration,
      'mime_type': mimeType,
      'thumbnail_url': thumbnailUrl,
      'download_url': downloadUrl,
      'created_at': createdAt.toIso8601String(),
      'last_accessed': lastAccessed?.toIso8601String(),
      'parent_folder_id': parentFolderId,
    };
  }

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      cloudFileId: json['cloud_file_id'] as String,
      type: MediaType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MediaType.unknown,
      ),
      size: json['size'] as int,
      duration: json['duration'] as int?,
      mimeType: json['mime_type'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      downloadUrl: json['download_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastAccessed: json['last_accessed'] != null
          ? DateTime.parse(json['last_accessed'] as String)
          : null,
      parentFolderId: json['parent_folder_id'] as String?,
    );
  }

  factory MediaItem.fromCloudFile(Map<String, dynamic> json, String path) {
    final filename = json['server_filename'] as String;
    final mediaType = _getMediaType(filename);
    
    return MediaItem(
      id: json['file_id']?.toString() ?? '',
      name: filename,
      path: path,
      cloudFileId: json['file_id']?.toString() ?? '',
      type: mediaType,
      size: json['size'] as int? ?? 0,
      mimeType: _getMimeType(filename),
      thumbnailUrl: json['thumbs']?['url1'] as String?,
      downloadUrl: null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['ctime'] as int? ?? 0) * 1000,
      ),
      lastAccessed: null,
      parentFolderId: json['parent_id']?.toString(),
    );
  }

  static MediaType _getMediaType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    const videoExts = ['mp4', 'mkv', 'avi', 'webm', 'mov', 'wmv', 'flv'];
    const audioExts = ['mp3', 'm4a', 'wav', 'flac', 'aac', 'ogg', 'wma'];
    
    if (videoExts.contains(ext)) return MediaType.video;
    if (audioExts.contains(ext)) return MediaType.audio;
    if (ext.isEmpty || json['isdir'] == 1) return MediaType.folder;
    return MediaType.unknown;
  }

  static String _getMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    const mimeTypes = {
      'mp4': 'video/mp4',
      'mkv': 'video/x-matroska',
      'avi': 'video/x-msvideo',
      'webm': 'video/webm',
      'mp3': 'audio/mpeg',
      'm4a': 'audio/mp4',
      'wav': 'audio/wav',
      'flac': 'audio/flac',
    };
    return mimeTypes[ext] ?? 'application/octet-stream';
  }
}
