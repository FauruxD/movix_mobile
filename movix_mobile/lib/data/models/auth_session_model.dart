import 'admin_user_model.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AdminUser user;

  bool get isAdmin => user.role == 'Admin';

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: '${json['token'] ?? ''}',
      user: AdminUser.fromJson(
        Map<String, dynamic>.from(json['user'] as Map? ?? const {}),
      ),
    );
  }
}

class AuthState {
  const AuthState({required this.status, this.session, this.message});

  const AuthState.checking()
    : status = AuthStatus.checking,
      session = null,
      message = null;

  const AuthState.guest({this.message})
    : status = AuthStatus.guest,
      session = null;

  const AuthState.authenticated(this.session)
    : status = AuthStatus.authenticated,
      message = null;

  final AuthStatus status;
  final AuthSession? session;
  final String? message;

  bool get isChecking => status == AuthStatus.checking;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isAdmin => session?.isAdmin ?? false;
}

enum AuthStatus { checking, guest, authenticated }
