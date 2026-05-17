import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final ApiClient _apiClient;

  TaskRepositoryImpl(this._apiClient);

  @override
  AppFuture<List<TaskEntity>> getTasks({String? status, String? projectId}) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.tasks,
        queryParameters: {
          if (status != null) 'status': status,
          if (projectId != null) 'project_id': projectId,
        },
      );
      final data = response.data as List? ?? [];
      return right(data.map((e) => TaskModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<TaskEntity> getTask(String id) async {
    try {
      final response = await _apiClient.dio.get('${AppConstants.tasks}$id');
      return right(TaskModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<TaskEntity> createTask({
    required String title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  }) async {
    try {
      final request = TaskCreateRequest(
        title: title,
        description: description,
        status: status,
        projectId: projectId,
        assigneeId: assigneeId,
      );
      final response = await _apiClient.dio.post(AppConstants.tasks, data: request.toJson());
      return right(TaskModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<TaskEntity> updateTask(String id, {
    String? title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  }) async {
    try {
      final request = TaskUpdateRequest(
        title: title,
        description: description,
        status: status,
        projectId: projectId,
        assigneeId: assigneeId,
      );
      final response = await _apiClient.dio.patch('${AppConstants.tasks}$id', data: request.toJson());
      return right(TaskModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<Unit> deleteTask(String id) async {
    try {
      await _apiClient.dio.delete('${AppConstants.tasks}$id');
      return right(unit);
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}
