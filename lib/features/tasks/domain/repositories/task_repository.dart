import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  AppFuture<List<TaskEntity>> getTasks({String? status, String? projectId});
  AppFuture<TaskEntity> getTask(String id);
  AppFuture<TaskEntity> createTask({
    required String title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  });
  AppFuture<TaskEntity> updateTask(String id, {
    String? title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  });
  AppFuture<Unit> deleteTask(String id);
}
