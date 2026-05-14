import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'webdav_models.dart';

class WebDAVClient {
  WebDAVCredentials? _credentials;
  final http.Client _httpClient;
  Map<String, String> _defaultHeaders = {};

  WebDAVClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  bool get isConnected => _credentials != null;

  Future<void> connect(WebDAVCredentials credentials) async {
    _credentials = credentials;

    final auth = base64Encode(
      utf8.encode('${credentials.username}:${credentials.password}'),
    );
    _defaultHeaders = {
      'Authorization': 'Basic $auth',
      'Content-Type': 'application/xml',
    };

    final connected = await checkConnection();
    if (!connected) {
      throw Exception('Failed to connect to WebDAV server');
    }
  }

  Future<void> disconnect() async {
    _credentials = null;
    _defaultHeaders.clear();
  }

  Future<bool> checkConnection() async {
    if (_credentials == null) return false;

    try {
      final response = await _httpClient
          .request(
            Uri.parse(_credentials!.baseUrl),
            method: 'OPTIONS',
            headers: _defaultHeaders,
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<List<WebDAVFile>> listFiles(String path) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);
    final propfindBody = '''
<?xml version="1.0" encoding="utf-8"?>
<d:propfind xmlns:d="DAV:">
  <d:prop>
    <d:displayname/>
    <d:getcontentlength/>
    <d:getcontenttype/>
    <d:getlastmodified/>
  </d:prop>
</d:propfind>
''';

    try {
      final response = await _httpClient
          .post(
            Uri.parse(url),
            headers: {
              ..._defaultHeaders,
              'Depth': '1',
            },
            body: propfindBody,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 207) {
        return _parseMultiStatus(response.body);
      } else {
        throw Exception('Failed to list files: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('WebDAV list error: $e');
    }
  }

  Future<WebDAVFile?> getFileInfo(String path) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);
    final propfindBody = '''
<?xml version="1.0" encoding="utf-8"?>
<d:propfind xmlns:d="DAV:">
  <d:prop>
    <d:displayname/>
    <d:getcontentlength/>
    <d:getcontenttype/>
    <d:getlastmodified/>
  </d:prop>
</d:propfind>
''';

    try {
      final response = await _httpClient
          .post(
            Uri.parse(url),
            headers: {
              ..._defaultHeaders,
              'Depth': '0',
            },
            body: propfindBody,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 207) {
        final files = _parseMultiStatus(response.body);
        return files.isNotEmpty ? files.first : null;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Stream<List<int>>> downloadFile(String path) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);

    try {
      final response = await _httpClient
          .send(
            http.Request('GET', Uri.parse(url))
              ..headers.addAll(_defaultHeaders),
          )
          .timeout(const Duration(minutes: 10));

      if (response.statusCode == 200) {
        return response.stream;
      } else {
        throw Exception('Failed to download file: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('WebDAV download error: $e');
    }
  }

  Future<void> uploadFile(String path, List<int> data) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);

    try {
      final response = await _httpClient
          .put(
            Uri.parse(url),
            headers: {
              ..._defaultHeaders,
              'Content-Type': 'application/octet-stream',
            },
            body: data,
          )
          .timeout(const Duration(minutes: 10));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to upload file: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('WebDAV upload error: $e');
    }
  }

  Future<bool> createDirectory(String path) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);

    try {
      final response = await _httpClient
          .request(
            Uri.parse(url),
            method: 'MKCOL',
            headers: _defaultHeaders,
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteFile(String path) async {
    if (_credentials == null) {
      throw Exception('Not connected to WebDAV server');
    }

    final url = _makeUrl(path);

    try {
      final response = await _httpClient
          .delete(
            Uri.parse(url),
            headers: _defaultHeaders,
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<List<WebDAVFile>> search(String query, {String? folder}) async {
    final targetFolder = folder ?? '/';
    final files = await listFiles(targetFolder);

    return files
        .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  String _makeUrl(String path) {
    var baseUrl = _credentials!.baseUrl;
    if (path.startsWith('/')) {
      path = path.substring(1);
    }
    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    return '$baseUrl/$path';
  }

  List<WebDAVFile> _parseMultiStatus(String xmlBody) {
    final files = <WebDAVFile>[];

    final hrefPattern = RegExp(r'<d:href>([^<]+)</d:href>');
    final lengthPattern = RegExp(r'<d:getcontentlength>([^<]+)</d:getcontentlength>');
    final typePattern = RegExp(r'<d:getcontenttype>([^<]+)</d:getcontenttype>');
    final modifiedPattern = RegExp(r'<d:getlastmodified>([^<]+)</d:getlastmodified>');

    final hrefMatches = hrefPattern.allMatches(xmlBody).toList();

    for (var i = 0; i < hrefMatches.length; i++) {
      final href = hrefMatches[i].group(1) ?? '';

      if (href == '/' || href.isEmpty) continue;

      final lengthMatch = i < lengthPattern.allMatches(xmlBody).length
          ? lengthPattern.allMatches(xmlBody).toList()[i]
          : null;
      final typeMatch = i < typePattern.allMatches(xmlBody).length
          ? typePattern.allMatches(xmlBody).toList()[i]
          : null;
      final modifiedMatch = i < modifiedPattern.allMatches(xmlBody).length
          ? modifiedPattern.allMatches(xmlBody).toList()[i]
          : null;

      final name = p.basename(Uri.decodeFull(href));
      if (name.isEmpty) continue;

      files.add(WebDAVFile(
        path: href,
        name: name,
        size: int.tryParse(lengthMatch?.group(1) ?? '0') ?? 0,
        modified: modifiedMatch != null
            ? HttpDate.parse(modifiedMatch.group(1)!)
            : null,
        isDirectory: typeMatch?.group(1) == 'httpd/unix-directory',
        mimeType: typeMatch?.group(1),
      ));
    }

    return files;
  }

  void dispose() {
    _httpClient.close();
  }
}
