class StorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String userName = 'user_name';

  static const String baiduAccessToken = 'baidu_access_token';
  static const String baiduRefreshToken = 'baidu_refresh_token';
  static const String baiduTokenExpiry = 'baidu_token_expiry';
  static const String baiduUserId = 'baidu_user_id';

  static const String webdavServers = 'webdav_servers';
  static const String lastSyncTime = 'last_sync_time';

  static const String appSettings = 'app_settings';
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';

  static const String videoProgresses = 'video_progresses';
  static const String listenRecords = 'listen_records';
  static const String offlineQueue = 'offline_queue';

  static const String rootFolderId = 'root_folder_id';
  static const String syncFolderId = 'sync_folder_id';
}

class DatabaseKeys {
  static const String databaseName = 'xuntingbao.db';
  static const int databaseVersion = 1;

  static const String usersTable = 'users';
  static const String cloudConnectionsTable = 'cloud_connections';
  static const String videosTable = 'videos';
  static const String audiosTable = 'audios';
  static const String watchRecordsTable = 'watch_records';
  static const String listenRecordsTable = 'listen_records';
  static const String syncQueueTable = 'sync_queue';
}

class AppKeys {
  static const String baiduAppKey = 'YOUR_BAIDU_APP_KEY';
  static const String baiduAppSecret = 'YOUR_BAIDU_APP_SECRET';
  static const String baiduRedirectUri = 'xuntingbao://callback';

  static const String jwtSecret = 'YOUR_JWT_SECRET';
  static const String encryptionKey = 'YOUR_ENCRYPTION_KEY';
}
