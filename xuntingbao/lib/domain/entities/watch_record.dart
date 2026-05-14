import 'package:equatable/equatable.dart';

enum WatchStatus { watching, completed, abandoned }

class WatchRecord extends Equatable {
  final String id;
  final String userId;
  final String videoId;
  final double progress;
  final int durationWatched;
  final int lastPosition;
  final WatchStatus status;
  final DateTime startedAt;
  final DateTime updatedAt;
  final bool synced;

  const WatchRecord({
    required this.id,
    required this.userId,
    required this.videoId,
    required this.progress,
    required this.durationWatched,
    required this.lastPosition,
    required this.status,
    required this.startedAt,
    required this.updatedAt,
    required this.synced,
  });

  bool get isCompleted => status == WatchStatus.completed;
  bool get isSynced => synced;
  int get progressPercent => (progress * 100).round();

  @override
  List<Object?> get props => [
        id,
        userId,
        videoId,
        progress,
        durationWatched,
        lastPosition,
        status,
        startedAt,
        updatedAt,
        synced,
      ];

  WatchRecord copyWith({
    String? id,
    String? userId,
    String? videoId,
    double? progress,
    int? durationWatched,
    int? lastPosition,
    WatchStatus? status,
    DateTime? startedAt,
    DateTime? updatedAt,
    bool? synced,
  }) {
    return WatchRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      videoId: videoId ?? this.videoId,
      progress: progress ?? this.progress,
      durationWatched: durationWatched ?? this.durationWatched,
      lastPosition: lastPosition ?? this.lastPosition,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'video_id': videoId,
      'progress': progress,
      'duration_watched': durationWatched,
      'last_position': lastPosition,
      'status': status.name,
      'started_at': startedAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced,
    };
  }

  factory WatchRecord.fromJson(Map<String, dynamic> json) {
    return WatchRecord(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      videoId: json['video_id'] as String,
      progress: (json['progress'] as num).toDouble(),
      durationWatched: json['duration_watched'] as int,
      lastPosition: json['last_position'] as int,
      status: WatchStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => WatchStatus.watching,
      ),
      startedAt: DateTime.parse(json['started_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      synced: json['synced'] as bool? ?? false,
    );
  }
}
