import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/storage/secure_storage.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService(this._dio, this._storage);

  final Dio _dio;
  final SecureStorage _storage;

  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'username': username, 'password': password},
    );

    final token = response.data['token'] as String;
    await _storage.saveToken(token);

    return UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } finally {
      await _storage.deleteToken();
    }
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _dio.get(ApiConstants.me);
    return UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
  }
}
