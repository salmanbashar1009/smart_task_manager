import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ApiClient _apiClient;

  ProjectRepositoryImpl(this._apiClient);

  @override
  AppFuture<List<ProjectEntity>> getProjects({int page = 1, int limit = 20}) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.projects,
        queryParameters: {'page': page, 'limit': limit},
      );
      final data = response.data as List? ?? [];
      return right(data.map((e) => ProjectModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<ProjectEntity> getProject(String id) async {
    try {
      final response = await _apiClient.dio.get('${AppConstants.projects}$id');
      return right(ProjectModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<ProjectEntity> createProject(String name, {String? description}) async {
    try {
      final request = ProjectCreateRequest(name: name, description: description);
      final response = await _apiClient.dio.post(AppConstants.projects, data: request.toJson());
      return right(ProjectModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<ProjectEntity> updateProject(String id, {String? name, String? description}) async {
    try {
      final request = ProjectUpdateRequest(name: name, description: description);
      final response = await _apiClient.dio.patch('${AppConstants.projects}$id', data: request.toJson());
      return right(ProjectModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<Unit> deleteProject(String id) async {
    try {
      await _apiClient.dio.delete('${AppConstants.projects}$id');
      return right(unit);
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}
