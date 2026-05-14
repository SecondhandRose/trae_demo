import 'package:equatable/equatable.dart';

enum CloudType { baiduPan, webdav }

enum ConnectionStatus { active, expired, error }

class CloudConnection extends Equatable {
  final String id;
  final String userId;
  final CloudType type;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? tokenExpiry;
  final String? rootFolderId;
  final ConnectionStatus status;
  final Map<String, dynamic>? extraData;
  final DateTime createdAt;
  final DateTime? lastSync;

  const CloudConnection({
    required this.id,
    required this.userId,
    required this.type,
    this.accessToken,
    this.refreshToken,
    this.tokenExpiry,
    this.rootFolderId,
    required this.status,
    this.extraData,
    required this.createdAt,
    this.lastSync,
  });

  bool get isActive => status == ConnectionStatus.active;
  bool get isExpired =>
      status == ConnectionStatus.expired ||
      (tokenExpiry != null && tokenExpiry!.isBefore(DateTime.now()));

  bool get isBaiduPan => type == CloudType.baiduPan;
  bool get isWebDAV => type == CloudType.webdav;

  String get displayName {
    if (isBaiduPan) return '百度网盘';
    if (isWebDAV) return extraData?['serverName'] ?? 'WebDAV';
    return 'Unknown';
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        accessToken,
        refreshToken,
        tokenExpiry,
        rootFolderId,
        status,
        extraData,
        createdAt,
        lastSync,
      ];

  CloudConnection copyWith({
    String? id,
    String? userId,
    CloudType? type,
    String? accessToken,
    String? refreshToken,
    DateTime? tokenExpiry,
    String? rootFolderId,
    ConnectionStatus? status,
    Map<String, dynamic>? extraData,
    DateTime? createdAt,
    DateTime? lastSync,
  }) {
    return CloudConnection(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenExpiry: tokenExpiry ?? this.tokenExpiry,
      rootFolderId: rootFolderId ?? this.rootFolderId,
      status: status ?? this.status,
      extraData: extraData ?? this.extraData,
      createdAt: createdAt ?? this.createdAt,
      lastSync: lastSync ?? this.lastSync,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.name,
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'token_expiry': tokenExpiry?.toIso8601String(),
      'root_folder_id': rootFolderId,
      'status': status.name,
      'extra_data': extraData,
      'created_at': createdAt.toIso8601String(),
      'last_sync': lastSync?.toIso8601String(),
    };
  }

  factory CloudConnection.fromJson(Map<String, dynamic> json) {
    return CloudConnection(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: CloudType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CloudType.baiduPan,
      ),
      accessToken: json['access_token'] as String?,
      refreshToken: json['refresh_token'] as String?,
      tokenExpiry: json['token_expiry'] != null
          ? DateTime.parse(json['token_expiry'] as String)
          : null,
      rootFolderId: json['root_folder_id'] as String?,
      status: ConnectionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ConnectionStatus.active,
      ),
      extraData: json['extra_data'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastSync: json['last_sync'] != null
          ? DateTime.parse(json['last_sync'] as String)
          : null,
    );
  }
}
