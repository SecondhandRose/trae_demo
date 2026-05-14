import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;

class WebDAVFile {
  final String path;
  final String name;
  final int size;
  final DateTime? modified;
  final bool isDirectory;
  final String? mimeType;

  WebDAVFile({
    required this.path,
    required this.name,
    required this.size,
    this.modified,
    this.isDirectory = false,
    this.mimeType,
  });

  String get extension => p.extension(name).toLowerCase().replaceAll('.', '');

  bool get isVideo {
    const videoExts = ['mp4', 'mkv', 'avi', 'webm', 'mov', 'wmv', 'flv'];
    return videoExts.contains(extension);
  }

  bool get isAudio {
    const audioExts = ['mp3', 'm4a', 'wav', 'flac', 'aac', 'ogg', 'wma'];
    return audioExts.contains(extension);
  }

  factory WebDAVFile.fromResponse(Map<String, dynamic> response) {
    final href = response['href'] ?? '';
    final name = p.basename(Uri.decodeFull(href));

    return WebDAVFile(
      path: href,
      name: name,
      size: int.tryParse(response['getcontentlength']?.toString() ?? '0') ?? 0,
      modified: response['getlastmodified'] != null
          ? HttpDate.parse(response['getlastmodified'])
          : null,
      isDirectory: response['getcontenttype'] == 'httpd/unix-directory',
      mimeType: response['getcontenttype'],
    );
  }
}

class WebDAVCredentials {
  final String serverUrl;
  final String username;
  final String password;

  const WebDAVCredentials({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  String get baseUrl {
    var url = serverUrl;
    if (!url.endsWith('/')) url += '/';
    return url;
  }
}
