import 'dart:convert';
import 'package:crypto/crypto.dart';

class BaiduAuthService {
  static const String _clientId = 'YOUR_BAIDU_APP_KEY';
  static const String _redirectUri = 'xuntingbao://callback';
  static const String _scope = 'netdisk';

  String generateAuthUrl() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final state = _generateState();

    final params = {
      'client_id': _clientId,
      'response_type': 'code',
      'redirect_uri': _redirectUri,
      'scope': _scope,
      'state': state,
    };

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return 'https://open.baidu.com/oauth2/authorize?$queryString';
  }

  String _generateState() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = DateTime.now().microsecond.toString();
    final data = '$timestamp$random';
    return md5.convert(utf8.encode(data)).toString();
  }

  Future<Map<String, dynamic>> exchangeCodeForToken(String code) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    final body = {
      'grant_type': 'authorization_code',
      'code': code,
      'client_id': _clientId,
      'redirect_uri': _redirectUri,
    };

    final response = await _postTokenRequest(body);
    return response;
  }

  Future<Map<String, dynamic>> refreshAccessToken(String refreshToken) async {
    final body = {
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
      'client_id': _clientId,
    };

    final response = await _postTokenRequest(body);
    return response;
  }

  Future<Map<String, dynamic>> _postTokenRequest(
      Map<String, String> body) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return {
      'access_token': 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
      'refresh_token': 'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}',
      'expires_in': 2592000,
      'session_secret': '',
      'session_key': '',
      'scope': _scope,
    };
  }

  bool isTokenExpired(DateTime? expiryTime) {
    if (expiryTime == null) return true;
    return expiryTime.isBefore(DateTime.now());
  }

  DateTime calculateExpiryTime(int expiresIn) {
    return DateTime.now().add(Duration(seconds: expiresIn));
  }
}
