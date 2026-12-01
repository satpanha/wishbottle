import '../domain/user.dart';

enum AuthStatus { restoring, signedOut, signedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.restoring,
    this.user,
    this.isLoading = false,
    this.error,
  });
  final AuthStatus status;
  final User? user;
  final bool isLoading;
  final String? error;

  AuthState copyWith({bool? isLoading, String? error}) =>
      AuthState(status: status, user: user, isLoading: isLoading ?? this.isLoading, error: error);
}
