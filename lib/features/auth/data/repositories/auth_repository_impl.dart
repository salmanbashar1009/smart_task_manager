import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;

  AuthRepositoryImpl(this._apiClient);

  @override
  AppFuture<UserEntity> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        AppConstants.login,
        data: FormData.fromMap({'username': email, 'password': password}),
        options: Options(contentType: 'application/x-www-form-urlencoded'),
      );
      final authResponse = AuthResponseModel.fromJson(response.data);
      await _apiClient.setToken(authResponse.accessToken);
      
      // Fetch current user details
      final userResponse = await _apiClient.dio.get('/api/auth/me');
      final user = UserModel.fromJson(userResponse.data);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
      
      return right(user.toEntity());
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<UserEntity> register(String email, String password) async {
    try {
      final request = RegisterRequest(email: email, password: password);
      final response = await _apiClient.dio.post(
        AppConstants.register,
        data: request.toJson(),
      );
      final user = UserModel.fromJson(response.data);
      return right(user.toEntity());
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<Unit> logout() async {
    await _apiClient.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.userKey);
    return right(unit);
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(AppConstants.userKey);
      if (userJson == null) return null;
      return UserModel.fromJson(jsonDecode(userJson)).toEntity();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _apiClient.getToken();
    return token != null && token.isNotEmpty;
  }
}
