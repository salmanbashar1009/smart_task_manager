import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/project_entity.dart';

abstract class ProjectRepository {
  AppFuture<List<ProjectEntity>> getProjects({int page = 1, int limit = 20});
  AppFuture<ProjectEntity> getProject(String id);
  AppFuture<ProjectEntity> createProject(String name, {String? description});
  AppFuture<ProjectEntity> updateProject(String id, {String? name, String? description});
  AppFuture<Unit> deleteProject(String id);
}
