class ApiConstants {
  static const String baiduPanBaseUrl = 'https://pan.baidu.com';
  static const String baiduPanApiUrl = 'https://pan.baidu.com/rest/2.0';
  static const String baiduPanOAuthUrl = 'https://open.baidu.com/oauth2/authorize';
  static const String baiduPanTokenUrl = 'https://open.baidu.com/oauth2/token';

  static const String webdavDefaultPort = '8080';

  static const String appBaseUrl = 'https://api.xuntingbao.com';
  static const String appApiVersion = 'v1';

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 60);
  static const Duration uploadTimeout = Duration(minutes: 5);

  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 1);
}

class BaiduPanApi {
  static const String authorize = '/oauth/1.0/authorize';
  static const String token = '/oauth/2.0/token';
  static const String profile = '/rest/2.0/xpan/nas';
  static const String files = '/rest/2.0/xpan/file';
  static const String listFiles = '/rest/2.0/xpan/file';
  static const String search = '/rest/2.0/xpan/file';
  static const String download = '/rest/2.0/xpan/file';
  static const String thumbnail = '/rest/2.0/xpan/file';
}

class AppApi {
  static const String auth = '/api/v1/auth';
  static const String user = '/api/v1/user';
  static const String sync = '/api/v1/sync';
  static const String cloud = '/api/v1/cloud';
  static const String media = '/api/v1/media';

  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String refreshToken = '$auth/refresh';
  static const String watchRecords = '$sync/watch-records';
  static const String listenRecords = '$sync/listen-records';
  static const String audioLinks = '$sync/audio-links';
}
