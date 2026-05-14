import 'package:get_it/get_it.dart';
import '../services/baidu_pan/baidu_pan.dart';
import '../services/webdav/webdav.dart';
import '../services/player/video_player_service.dart';
import '../services/player/audio_player_service.dart';
import '../services/sync/sync_service.dart';
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/cloud/cloud_bloc.dart';
import '../presentation/blocs/player/player_bloc.dart';
import '../presentation/blocs/listen/listen_bloc.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  sl.registerLazySingleton<BaiduPanService>(() => BaiduPanService());
  sl.registerLazySingleton<WebDAVFileService>(() => WebDAVFileService());
  sl.registerLazySingleton<VideoPlayerService>(() => VideoPlayerService());
  sl.registerLazySingleton<AudioPlayerService>(() => AudioPlayerService());
  sl.registerLazySingleton<SyncService>(() => SyncService());

  sl.registerFactory<AuthBloc>(() => AuthBloc(
        baiduPanService: sl<BaiduPanService>(),
        webdavService: sl<WebDAVFileService>(),
      ));

  sl.registerFactory<CloudBloc>(() => CloudBloc(
        baiduPanService: sl<BaiduPanService>(),
        webdavService: sl<WebDAVFileService>(),
      ));

  sl.registerFactory<PlayerBloc>(() => PlayerBloc(
        videoPlayerService: sl<VideoPlayerService>(),
        syncService: sl<SyncService>(),
      ));

  sl.registerFactory<ListenBloc>(() => ListenBloc(
        audioPlayerService: sl<AudioPlayerService>(),
        syncService: sl<SyncService>(),
      ));

  await sl<SyncService>().initialize();
}
