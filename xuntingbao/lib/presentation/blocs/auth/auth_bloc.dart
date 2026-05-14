import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/cloud_connection.dart';
import '../../services/baidu_pan/baidu_pan.dart';
import '../../services/webdav/webdav.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final BaiduPanService _baiduPanService;
  final WebDAVFileService _webdavService;

  User? _currentUser;
  CloudConnection? _currentCloudConnection;

  AuthBloc({
    BaiduPanService? baiduPanService,
    WebDAVFileService? webdavService,
  })  : _baiduPanService = baiduPanService ?? BaiduPanService(),
        _webdavService = webdavService ?? WebDAVFileService(),
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthConnectBaiduPanRequested>(_onConnectBaiduPan);
    on<AuthConnectWebDAVRequested>(_onConnectWebDAV);
    on<AuthDisconnectCloudRequested>(_onDisconnectCloud);
  }

  User? get currentUser => _currentUser;
  CloudConnection? get currentCloudConnection => _currentCloudConnection;
  BaiduPanService get baiduPanService => _baiduPanService;
  WebDAVFileService get webdavService => _webdavService;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    await Future.delayed(const Duration(milliseconds: 500));

    _currentUser = User(
      id: 'user_001',
      username: '演示用户',
      email: 'demo@example.com',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );

    emit(AuthAuthenticated(_currentUser!));
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _currentUser = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        username: event.username,
        email: event.email,
        createdAt: DateTime.now(),
      );

      emit(AuthAuthenticated(_currentUser!));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    await Future.delayed(const Duration(milliseconds: 300));

    _currentUser = null;
    _currentCloudConnection = null;

    await _baiduPanService.disconnect();
    await _webdavService.disconnect();

    emit(AuthUnauthenticated());
  }

  Future<void> _onConnectBaiduPan(
    AuthConnectBaiduPanRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthCloudConnecting(CloudType.baiduPan));

    try {
      final connection = await _baiduPanService.authorize(event.authCode);

      _currentCloudConnection = connection;

      emit(AuthCloudConnected(connection));
    } catch (e) {
      emit(AuthError('连接百度网盘失败: ${e.toString()}'));
    }
  }

  Future<void> _onConnectWebDAV(
    AuthConnectWebDAVRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthCloudConnecting(CloudType.webdav));

    try {
      final connection = await _webdavService.connect(
        serverUrl: event.serverUrl,
        username: event.username,
        password: event.password,
      );

      _currentCloudConnection = connection;

      emit(AuthCloudConnected(connection));
    } catch (e) {
      emit(AuthError('连接WebDAV失败: ${e.toString()}'));
    }
  }

  Future<void> _onDisconnectCloud(
    AuthDisconnectCloudRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      if (_currentCloudConnection?.isBaiduPan ?? false) {
        await _baiduPanService.disconnect();
      } else if (_currentCloudConnection?.isWebDAV ?? false) {
        await _webdavService.disconnect();
      }

      _currentCloudConnection = null;

      if (_currentUser != null) {
        emit(AuthAuthenticated(_currentUser!));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError('断开连接失败: ${e.toString()}'));
    }
  }
}
