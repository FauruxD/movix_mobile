import 'package:dio/dio.dart';

import '../models/admin_user_model.dart';
import '../models/auth_session_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required String email,
    required String password,
    required String loginType,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'email': email, 'password': password, 'login_type': loginType},
    );

    return AuthSession.fromJson(response.data ?? const {});
  }

  Future<AdminUser> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      },
    );

    return AdminUser.fromJson(
      Map<String, dynamic>.from(response.data?['user'] as Map? ?? const {}),
    );
  }

  Future<AdminUser> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/auth/me');
    return AdminUser.fromJson(
      Map<String, dynamic>.from(response.data?['user'] as Map? ?? const {}),
    );
  }

  Future<void> logout() async {
    await _dio.post<void>('/api/auth/logout');
  }
}
