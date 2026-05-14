part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.username,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [username, email, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthConnectBaiduPanRequested extends AuthEvent {
  final String authCode;

  const AuthConnectBaiduPanRequested({required this.authCode});

  @override
  List<Object?> get props => [authCode];
}

class AuthConnectWebDAVRequested extends AuthEvent {
  final String serverUrl;
  final String username;
  final String password;

  const AuthConnectWebDAVRequested({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [serverUrl, username, password];
}

class AuthDisconnectCloudRequested extends AuthEvent {}
