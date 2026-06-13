import '../../core/services/secure_storage_service.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/admin_user_model.dart';
import '../models/auth_session_model.dart';

class AuthRepository {
  AuthRepository({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
  }) : _remoteDataSource = remoteDataSource,
       _secureStorage = secureStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;

  Future<AuthSession?> restoreSession() async {
    final token = await _secureStorage.readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final user = await _remoteDataSource.me();
      return AuthSession(token: token, user: user);
    } catch (_) {
      await _secureStorage.clearToken();
      return null;
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
    required bool isAdmin,
  }) async {
    final session = await _remoteDataSource.login(
      email: email,
      password: password,
      loginType: isAdmin ? 'admin' : 'user',
    );

    await _secureStorage.saveToken(session.token);
    return session;
  }

  Future<AdminUser> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    return _remoteDataSource.register(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
  }

  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } finally {
      await _secureStorage.clearToken();
    }
  }
}
