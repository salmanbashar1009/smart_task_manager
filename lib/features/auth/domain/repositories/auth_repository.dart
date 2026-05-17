import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  AppFuture<UserEntity> login(String email, String password);
  AppFuture<UserEntity> register(String email, String password);
  AppFuture<Unit> logout();
  Future<UserEntity?> getCurrentUser();
  Future<bool> isAuthenticated();
}
