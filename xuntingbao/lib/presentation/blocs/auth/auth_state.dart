part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthCloudConnecting extends AuthState {
  final CloudType type;

  const AuthCloudConnecting(this.type);

  @override
  List<Object?> get props => [type];
}

class AuthCloudConnected extends AuthState {
  final CloudConnection connection;

  const AuthCloudConnected(this.connection);

  @override
  List<Object?> get props => [connection];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
