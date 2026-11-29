import '../../../data/models/auth_user.dart';

enum AuthStatus { checking, unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  const AuthState.checking() : this(status: AuthStatus.checking);

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  const AuthState.authenticated(AuthUser user)
      : this(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AuthUser? user;

  bool get isChecking => status == AuthStatus.checking;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}
