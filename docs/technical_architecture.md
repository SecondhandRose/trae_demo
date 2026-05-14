# 英语启蒙熏听工具 - 技术架构设计文档

## 1. 系统架构概述

### 1.1 整体架构

**项目名称**：熏听宝 (XunTingBao)
**技术框架**：Flutter 3.x 跨平台开发
**核心特性**：TV端 + Android手机端，一套代码多端部署

```
┌────────────────────────────────────────┐
│            展示层 (Presentation)         │
│  ┌─────────────┐     ┌─────────────┐   │
│  │   TV端UI    │     │  手机端UI   │   │
│  │  (大屏幕)   │     │ (移动设备)  │   │
│  └──────┬──────┘     └──────┬──────┘   │
└─────────┼───────────────────┼──────────┘
          │                   │
          ▼                   ▼
┌────────────────────────────────────────┐
│           BLoC层 (Business Logic)       │
│  ┌─────────────────────────────────┐  │
│  │    PlayerBloc (播放控制)          │  │
│  │    SyncBloc (数据同步)           │  │
│  │    CloudBloc (网盘连接)          │  │
│  │    ListenBloc (熏听管理)          │  │
│  └─────────────────────────────────┘  │
└────────────────┬───────────────────────┘
                 │
                 ▼
┌────────────────────────────────────────┐
│            数据层 (Data Layer)           │
│  ┌───────────┐ ┌───────────┐ ┌───────┐ │
│  │ Repository│ │  Provider │ │ Cache │ │
│  └───────────┘ └───────────┘ └───────┘ │
└────────────────┬───────────────────────┘
                 │
                 ▼
┌────────────────────────────────────────┐
│           服务层 (Service Layer)         │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐  │
│  │ BaiduPan│ │  WebDAV │ │  Sync   │  │
│  │ Service │ │ Service │ │ Service │  │
│  └─────────┘ └─────────┘ └─────────┘  │
└────────────────────────────────────────┘
                 │
                 ▼
┌────────────────────────────────────────┐
│          外部服务 (External)              │
│  ┌──────────────┐ ┌──────────────┐     │
│  │   百度网盘    │ │    WebDAV    │     │
│  │    API       │ │   Server     │     │
│  └──────────────┘ └──────────────┘     │
└────────────────────────────────────────┘
```

## 2. Flutter项目结构

### 2.1 目录结构设计

```
xuntingbao/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   ├── api_constants.dart
│   │   │   └── storage_keys.dart
│   │   ├── errors/
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── network/
│   │   │   ├── api_client.dart
│   │   │   └── network_info.dart
│   │   ├── storage/
│   │   │   ├── secure_storage.dart
│   │   │   └── local_storage.dart
│   │   └── utils/
│   │       ├── extensions.dart
│   │       └── helpers.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── local/
│   │   │   │   ├── database.dart
│   │   │   │   ├── tables/
│   │   │   │   │   ├── users_table.dart
│   │   │   │   │   ├── videos_table.dart
│   │   │   │   │   ├── audios_table.dart
│   │   │   │   │   ├── watch_records_table.dart
│   │   │   │   │   └── listen_records_table.dart
│   │   │   │   └── daos/
│   │   │   │       ├── video_dao.dart
│   │   │   │       ├── audio_dao.dart
│   │   │   │       └── sync_dao.dart
│   │   │   └── remote/
│   │   │       ├── api_service.dart
│   │   │       └── sync_api.dart
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── video_model.dart
│   │   │   ├── audio_model.dart
│   │   │   ├── watch_record_model.dart
│   │   │   └── listen_record_model.dart
│   │   └── repositories/
│   │       ├── auth_repository_impl.dart
│   │       ├── cloud_repository_impl.dart
│   │       ├── media_repository_impl.dart
│   │       └── sync_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── user.dart
│   │   │   ├── video.dart
│   │   │   ├── audio.dart
│   │   │   ├── watch_record.dart
│   │   │   └── listen_record.dart
│   │   ├── repositories/
│   │   │   ├── auth_repository.dart
│   │   │   ├── cloud_repository.dart
│   │   │   ├── media_repository.dart
│   │   │   └── sync_repository.dart
│   │   └── usecases/
│   │       ├── auth/
│   │       │   ├── login_usecase.dart
│   │       │   └── logout_usecase.dart
│   │       ├── media/
│   │       │   ├── get_videos_usecase.dart
│   │       │   ├── get_audios_usecase.dart
│   │       │   └── sync_media_usecase.dart
│   │       ├── player/
│   │       │   ├── play_video_usecase.dart
│   │       │   └── update_progress_usecase.dart
│   │       └── listen/
│   │           ├── get_listen_list_usecase.dart
│   │           └── update_listen_status_usecase.dart
│   ├── presentation/
│   │   ├── blocs/
│   │   │   ├── auth/
│   │   │   │   ├── auth_bloc.dart
│   │   │   │   ├── auth_event.dart
│   │   │   │   └── auth_state.dart
│   │   │   ├── cloud/
│   │   │   │   ├── cloud_bloc.dart
│   │   │   │   ├── cloud_event.dart
│   │   │   │   └── cloud_state.dart
│   │   │   ├── player/
│   │   │   │   ├── player_bloc.dart
│   │   │   │   ├── player_event.dart
│   │   │   │   └── player_state.dart
│   │   │   ├── listen/
│   │   │   │   ├── listen_bloc.dart
│   │   │   │   ├── listen_event.dart
│   │   │   │   └── listen_state.dart
│   │   │   └── sync/
│   │   │       ├── sync_bloc.dart
│   │   │       ├── sync_event.dart
│   │   │       └── sync_state.dart
│   │   ├── pages/
│   │   │   ├── tv/
│   │   │   │   ├── home_page_tv.dart
│   │   │   │   ├── video_player_page_tv.dart
│   │   │   │   ├── file_browser_page_tv.dart
│   │   │   │   └── settings_page_tv.dart
│   │   │   └── phone/
│   │   │       ├── home_page_phone.dart
│   │   │       ├── listen_list_page.dart
│   │   │       ├── audio_player_page.dart
│   │   │       └── settings_page_phone.dart
│   │   └── widgets/
│   │       ├── common/
│   │       │   ├── loading_indicator.dart
│   │       │   ├── error_widget.dart
│   │       │   └── empty_state.dart
│   │       ├── tv/
│   │       │   ├── tv_video_card.dart
│   │       │   ├── tv_focus_node.dart
│   │       │   └── tv_remote_controller.dart
│   │       └── phone/
│   │           ├── phone_audio_card.dart
│   │           ├── mini_player.dart
│   │           └── progress_bar.dart
│   ├── services/
│   │   ├── baidu_pan/
│   │   │   ├── baidu_auth_service.dart
│   │   │   ├── baidu_file_service.dart
│   │   │   └── baidu_api_client.dart
│   │   ├── webdav/
│   │   │   ├── webdav_client.dart
│   │   │   └── webdav_file_service.dart
│   │   ├── player/
│   │   │   ├── video_player_service.dart
│   │   │   └── audio_player_service.dart
│   │   └── sync/
│   │       ├── sync_service.dart
│   │       └── offline_queue.dart
│   └── injection_container.dart
├── test/
├── integration_test/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── res/values/
│           ├── strings.xml
│           └── themes.xml
└── pubspec.yaml
```

## 3. 数据库设计 (Drift/SQLite)

### 3.1 数据库架构

```dart
// 数据库版本管理
const databaseVersion = 1;
const databaseName = 'xuntingbao.db';
```

### 3.2 表结构设计

#### 3.2.1 用户表 (users)

```dart
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get username => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get avatar => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastLogin => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

#### 3.2.2 网盘连接表 (cloud_connections)

```dart
class CloudConnections extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get type => text()(); // 'baidu_pan' | 'webdav'
  TextColumn get accessToken => text()();
  TextColumn get refreshToken => text().nullable()();
  TextColumn get tokenExpiry => dateTime().nullable()();
  TextColumn get rootFolderId => text().nullable()();
  TextColumn get status => text()(); // 'active' | 'expired' | 'error'
  TextColumn get extraData => text().nullable()(); // JSON配置
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastSync => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

#### 3.2.3 视频资源表 (videos)

```dart
class Videos extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get connectionId => text().references(CloudConnections, #id)();
  TextColumn get name => text()();
  TextColumn get path => text()();
  TextColumn get cloudFileId => text()();
  IntColumn get size => integer()();
  IntColumn get duration => integer()(); // 秒
  TextColumn get mimeType => text()();
  TextColumn get thumbnailUrl => text().nullable()();
  TextColumn get downloadUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastAccessed => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

#### 3.2.4 音频资源表 (audios)

```dart
class Audios extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get connectionId => text().references(CloudConnections, #id)();
  TextColumn get name => text()();
  TextColumn get path => text()();
  TextColumn get cloudFileId => text()();
  IntColumn get size => integer()();
  IntColumn get duration => integer()(); // 秒
  TextColumn get mimeType => text()();
  TextColumn get downloadUrl => text().nullable()();
  TextColumn get sourceVideoId => text().nullable()(); // 关联的视频ID
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
```

#### 3.2.5 观看记录表 (watch_records)

```dart
class WatchRecords extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get videoId => text().references(Videos, #id)();
  RealColumn get progress => real()(); // 0.0 - 1.0
  IntColumn get durationWatched => integer()(); // 秒
  IntColumn get lastPosition => integer()(); // 秒
  TextColumn get status => text()(); // 'watching' | 'completed' | 'abandoned'
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
```

#### 3.2.6 熏听记录表 (listen_records)

```dart
class ListenRecords extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get audioId => text().references(Audios, #id)();
  TextColumn get status => text()(); // 'pending' | 'listening' | 'completed'
  IntColumn get listenedDuration => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
```

### 3.3 数据库关系图

```
┌──────────────┐
│    users     │
│──────────────│
│ id (PK)      │
│ username     │
│ email        │
└──────┬───────┘
       │
       │ 1:N
       ▼
┌──────────────┐
│cloud_connects │
│──────────────│
│ id (PK)      │
│ user_id (FK) │
│ type         │
│ tokens       │
└──────┬───────┘
       │
       │ 1:N
       ▼
┌──────────────┐     ┌──────────────┐
│   videos     │     │    audios    │
│──────────────│     │──────────────│
│ id (PK)      │     │ id (PK)      │
│ connection_id│     │ connection_id│
│ cloud_file_id│     │ cloud_file_id│
│ duration     │◄───►│ source_video │
└──────┬───────┘     └──────────────┘
       │
       │ 1:N
       ▼
┌──────────────┐
│watch_records │
│──────────────│
│ id (PK)      │
│ video_id (FK)│──────────────┐
│ progress     │              │
│ synced       │              │
└──────────────┘              │
                              │ 自动生成
                              ▼
                     ┌──────────────┐
                     │listen_records│
                     │──────────────│
                     │ id (PK)      │
                     │ audio_id (FK)│
                     │ status       │
                     │ synced       │
                     └──────────────┘
```

## 4. 核心服务设计

### 4.1 百度网盘服务 (BaiduPanService)

```dart
class BaiduPanService {
  // OAuth2.0 授权
  Future<AuthResult> authorize(String authCode);
  Future<AuthResult> refreshToken(String refreshToken);

  // 文件操作
  Future<List<CloudFile>> listFiles(String folderId);
  Future<String> getDownloadUrl(String fileId);
  Future<String> getUploadUrl(String filePath);
  Future<List<CloudFile>> searchFiles(String query);

  // 视频流处理
  Stream<List<int>> streamVideo(String fileId);
  Stream<List<int>> streamAudio(String fileId);
}
```

#### 4.1.1 授权流程

```
用户点击"连接百度网盘"
        ↓
打开OAuth授权页面 (https://open.baidu.com/oauth2/authorize)
        ↓
用户扫码/登录授权
        ↓
获取Authorization Code
        ↓
用Code换取Access Token + Refresh Token
        ↓
存储Token到SecureStorage
        ↓
授权完成
```

### 4.2 WebDAV服务 (WebDAVService)

```dart
class WebDAVService {
  // 连接管理
  Future<bool> connect(String serverUrl, String username, String password);
  Future<void> disconnect();

  // 文件操作 (符合WebDAV协议)
  Future<List<WebDAVFile>> listFiles(String path);
  Future<WebDAVFile?> getFileInfo(String path);
  Future<InputStream> downloadFile(String path);
  Future<void> uploadFile(String path, InputStream data);

  // 搜索
  Future<List<WebDAVFile>> search(String query, {String? folder});
}
```

### 4.3 视频播放服务 (VideoPlayerService)

```dart
class VideoPlayerService {
  // 播放器控制
  Future<void> initialize(String videoUrl);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> dispose();

  // 状态流
  Stream<PlayerState> get stateStream;
  Stream<Duration> get positionStream;
  Stream<Duration> get durationStream;

  // 当前状态
  PlayerState get currentState;
  Duration get currentPosition;
  Duration get totalDuration;
}
```

### 4.4 音频播放服务 (AudioPlayerService)

```dart
class AudioPlayerService {
  // 播放列表管理
  Future<void> setPlaylist(List<AudioItem> items, {int startIndex = 0});
  Future<void> addToPlaylist(AudioItem item);
  Future<void> removeFromPlaylist(String audioId);
  Future<void> clearPlaylist();

  // 播放控制
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> playNext();
  Future<void> playPrevious();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);

  // 播放模式
  Future<void> setPlayMode(PlayMode mode); // 单曲循环、列表循环、随机

  // 状态流
  Stream<AudioPlayerState> get stateStream;
  Stream<Duration> get positionStream;
  Stream<AudioItem?> get currentItemStream;

  // 后台播放
  Future<void> enableBackgroundPlay();
  Future<void> setSleepTimer(Duration duration);
}
```

### 4.5 数据同步服务 (SyncService)

```dart
class SyncService {
  // 同步策略
  Future<void> syncAll();
  Future<void> syncWatchRecords();
  Future<void> syncListenRecords();
  Future<void> syncMediaMetadata();

  // 冲突解决
  Future<SyncResult> resolveConflict(SyncItem local, SyncItem remote);

  // 离线队列
  Future<void> queueOfflineOperation(OfflineOperation operation);
  Future<void> processOfflineQueue();

  // 状态监听
  Stream<SyncStatus> get syncStatusStream;
  Future<SyncStats> getSyncStats();
}
```

## 5. BLoC状态管理设计

### 5.1 AuthBloc (认证状态)

```dart
// Events
abstract class AuthEvent {}
class AuthCheckRequested extends AuthEvent {}
class AuthLoginRequested extends AuthEvent { String email, password; }
class AuthLogoutRequested extends AuthEvent {}
class AuthConnectCloudRequested extends AuthEvent { CloudType type; }

// States
abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState { User user; }
class AuthUnauthenticated extends AuthState {}
class AuthCloudConnecting extends AuthState { CloudType type; }
class AuthCloudConnected extends AuthState { CloudConnection connection; }
class AuthError extends AuthState { String message; }
```

### 5.2 CloudBloc (网盘状态)

```dart
// Events
abstract class CloudEvent {}
class CloudLoadFilesRequested extends CloudEvent { String folderId; }
class CloudRefreshRequested extends CloudEvent {}
class CloudSearchRequested extends CloudEvent { String query; }
class CloudDisconnectRequested extends CloudEvent {}

// States
abstract class CloudState {}
class CloudInitial extends CloudState {}
class CloudLoading extends CloudState {}
class CloudLoaded extends CloudState {
  List<CloudFile> files;
  List<CloudFile> folders;
  String currentPath;
}
class CloudError extends CloudState { String message; }
```

### 5.3 PlayerBloc (播放器状态)

```dart
// Events
abstract class PlayerEvent {}
class PlayerInitializeRequested extends PlayerEvent { Video video; }
class PlayerPlayRequested extends PlayerEvent {}
class PlayerPauseRequested extends PlayerEvent {}
class PlayerSeekRequested extends PlayerEvent { Duration position; }
class PlayerProgressUpdated extends PlayerEvent { Duration position; }
class PlayerCompleted extends PlayerEvent {}
class PlayerDisposeRequested extends PlayerEvent {}

// States
abstract class PlayerState {}
class PlayerInitial extends PlayerState {}
class PlayerLoading extends PlayerState {}
class PlayerReady extends PlayerState {
  Video video;
  Duration position;
  Duration duration;
  bool isPlaying;
}
class PlayerPlaying extends PlayerState { /* 同PlayerReady */ }
class PlayerPaused extends PlayerState { /* 同PlayerReady */ }
class PlayerError extends PlayerState { String message; }
```

### 5.4 ListenBloc (熏听状态)

```dart
// Events
abstract class ListenEvent {}
class ListenLoadRequested extends ListenEvent {}
class ListenPlayRequested extends ListenEvent { Audio audio; }
class ListenPauseRequested extends ListenEvent {}
class ListenNextRequested extends ListenEvent {}
class ListenPreviousRequested extends ListenEvent {}
class ListenCompleteRequested extends ListenEvent { String audioId; }
class ListenProgressUpdated extends ListenEvent { Audio audio, Duration position; }

// States
abstract class ListenState {}
class ListenInitial extends ListenState {}
class ListenLoading extends ListenState {}
class ListenLoaded extends ListenState {
  List<Audio> pendingList;
  List<Audio> completedList;
}
class ListenPlaying extends ListenState {
  Audio currentAudio;
  List<Audio> playlist;
  int currentIndex;
  Duration position;
  Duration duration;
}
class ListenPaused extends ListenState { /* 同ListenPlaying */ }
class ListenError extends ListenState { String message; }
```

### 5.5 SyncBloc (同步状态)

```dart
// Events
abstract class SyncEvent {}
class SyncStarted extends SyncEvent {}
class SyncCompleted extends SyncEvent {}
class SyncFailed extends SyncEvent { String error; }
class SyncProgressUpdated extends SyncEvent { double progress; }
class SyncOfflineActionQueued extends SyncEvent { OfflineAction action; }

// States
abstract class SyncState {}
class SyncIdle extends SyncState {}
class SyncInProgress extends SyncState {
  double progress;
  String currentTask;
}
class SyncCompleted extends SyncState {
  DateTime lastSyncTime;
  int itemsSynced;
}
class SyncFailed extends SyncState { String error; }
class SyncOffline extends SyncState { int pendingCount; }
```

## 6. API接口设计

### 6.1 认证接口

#### POST /api/auth/register
注册新用户
```json
Request:
{
  "username": "string",
  "email": "string",
  "password": "string"
}

Response:
{
  "success": true,
  "data": {
    "user_id": "string",
    "token": "string"
  }
}
```

#### POST /api/auth/login
用户登录
```json
Request:
{
  "email": "string",
  "password": "string"
}

Response:
{
  "success": true,
  "data": {
    "user_id": "string",
    "token": "string",
    "refresh_token": "string"
  }
}
```

### 6.2 同步接口

#### POST /api/sync/watch-records
同步观看记录
```json
Request:
{
  "records": [
    {
      "id": "string",
      "video_id": "string",
      "progress": 0.75,
      "last_position": 1800,
      "status": "watching",
      "updated_at": "2026-05-14T10:00:00Z"
    }
  ]
}

Response:
{
  "success": true,
  "synced": ["record_id_1", "record_id_2"],
  "conflicts": []
}
```

#### POST /api/sync/listen-records
同步熏听记录
```json
Request:
{
  "records": [
    {
      "id": "string",
      "audio_id": "string",
      "status": "completed",
      "listened_duration": 1800,
      "completed_at": "2026-05-14T10:00:00Z"
    }
  ]
}

Response:
{
  "success": true,
  "synced": ["record_id_1"]
}
```

#### GET /api/sync/audio-links
获取音频直链（用于熏听）
```json
Request:
?video_id=xxx

Response:
{
  "success": true,
  "data": {
    "audio_id": "string",
    "download_url": "string",
    "expires_at": "2026-05-14T11:00:00Z"
  }
}
```

## 7. 安全机制

### 7.1 认证与授权
- JWT Token 认证
- Token 自动刷新机制
- 敏感数据加密存储（flutter_secure_storage）

### 7.2 数据传输安全
- HTTPS 强制使用
- 请求签名验证
- 防止重放攻击

### 7.3 数据存储安全
- SQLite 数据库本地加密
- 网盘Access Token加密存储
- 自动清除过期Token

## 8. 性能优化策略

### 8.1 视频播放优化
- 分段加载（Range Request）
- 预加载下一个视频
- 视频缩略图缓存
- 码率自适应（根据网络状况）

### 8.2 数据同步优化
- 增量同步（只同步变更数据）
- 离线队列批量提交
- 压缩传输数据
- 冲突自动解决策略

### 8.3 列表加载优化
- 分页加载（每页20条）
- 图片懒加载
- 列表滚动优化
- 搜索结果缓存

## 9. 错误处理机制

### 9.1 错误分类
```dart
enum ErrorType {
  network,      // 网络错误
  auth,          // 认证错误
  cloud,         // 网盘错误
  player,        // 播放错误
  storage,       // 存储错误
  unknown        // 未知错误
}
```

### 9.2 重试策略
```dart
class RetryPolicy {
  static const maxRetries = 3;
  static const initialDelay = Duration(seconds: 1);
  static const maxDelay = Duration(seconds: 30);

  // 指数退避算法
  Duration getNextDelay(int attempt) {
    return min(initialDelay * pow(2, attempt), maxDelay);
  }
}
```

### 9.3 用户友好的错误提示
- 网络错误：提示检查网络连接，提供重试按钮
- 认证过期：自动跳转登录页面
- 网盘错误：根据具体错误显示对应提示
- 播放错误：显示"视频暂不支持播放"并提供替代方案

## 10. 测试策略

### 10.1 单元测试
- 所有Repository实现
- 所有UseCase
- 所有BLoC逻辑
- 工具类和辅助函数

### 10.2 集成测试
- 数据库操作
- API请求
- 文件系统操作
- 播放器功能

### 10.3 端到端测试
- 完整用户流程
- TV端遥控器交互
- 手机端触控交互
- 跨端同步流程

## 11. 部署架构

### 11.1 开发环境
- Flutter SDK: 3.x
- Dart SDK: 3.x
- Android Studio / VS Code
- Android TV 模拟器

### 11.2 后端服务（可选MVP）
- 认证服务：Firebase Auth
- 同步API：Cloudflare Workers
- 数据库：PostgreSQL (云端)

### 11.3 发布准备
- TV端：Google Play (Android TV)
- 手机端：Google Play + 应用宝 + 华为应用市场

---

*文档版本：v1.0*
*最后更新：2026-05-14*
