import 'package:equatable/equatable.dart';

enum ListenStatus { pending, listening, completed }

class ListenRecord extends Equatable {
  final String id;
  final String userId;
  final String audioId;
  final String? sourceVideoId;
  final ListenStatus status;
  final int listenedDuration;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool synced;

  const ListenRecord({
    required this.id,
    required this.userId,
    required this.audioId,
    this.sourceVideoId,
    required this.status,
    required this.listenedDuration,
    required this.createdAt,
    this.completedAt,
    required this.synced,
  });

  bool get isCompleted => status == ListenStatus.completed;
  bool get isPending => status == ListenStatus.pending;
  bool get isSynced => synced;

  @override
  List<Object?> get props => [
        id,
        userId,
        audioId,
        sourceVideoId,
        status,
        listenedDuration,
        createdAt,
        completedAt,
        synced,
      ];

  ListenRecord copyWith({
    String? id,
    String? userId,
    String? audioId,
    String? sourceVideoId,
    ListenStatus? status,
    int? listenedDuration,
    DateTime? createdAt,
    DateTime? completedAt,
    bool? synced,
  }) {
    return ListenRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      audioId: audioId ?? this.audioId,
      sourceVideoId: sourceVideoId ?? this.sourceVideoId,
      status: status ?? this.status,
      listenedDuration: listenedDuration ?? this.listenedDuration,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      synced: synced ?? this.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'audio_id': audioId,
      'source_video_id': sourceVideoId,
      'status': status.name,
      'listened_duration': listenedDuration,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'synced': synced,
    };
  }

  factory ListenRecord.fromJson(Map<String, dynamic> json) {
    return ListenRecord(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      audioId: json['audio_id'] as String,
      sourceVideoId: json['source_video_id'] as String?,
      status: ListenStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ListenStatus.pending,
      ),
      listenedDuration: json['listened_duration'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      synced: json['synced'] as bool? ?? false,
    );
  }
}
