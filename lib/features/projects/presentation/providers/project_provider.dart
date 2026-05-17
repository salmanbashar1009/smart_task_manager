import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import '../../../../core/network/api_client.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/repositories/project_repository.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepositoryImpl(ApiClient.instance);
});

final projectsProvider = StateNotifierProvider<ProjectsNotifier, AsyncValue<List<ProjectEntity>>>((ref) {
  return ProjectsNotifier(ref.watch(projectRepositoryProvider));
});

final selectedProjectProvider = StateProvider<ProjectEntity?>((ref) => null);

class ProjectsNotifier extends StateNotifier<AsyncValue<List<ProjectEntity>>> {
  final ProjectRepository _repository;
  final BehaviorSubject<List<ProjectEntity>> _projectsSubject = BehaviorSubject.seeded([]);

  ProjectsNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchProjects();
  }

  Stream<List<ProjectEntity>> get projectsStream => _projectsSubject.stream;

  Future<void> fetchProjects() async {
    state = const AsyncValue.loading();
    final result = await _repository.getProjects();
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (projects) {
        _projectsSubject.add(projects);
        state = AsyncValue.data(projects);
      },
    );
  }

  Future<bool> createProject(String name, {String? description}) async {
    final result = await _repository.createProject(name, description: description);
    return result.fold(
      (failure) => false,
      (project) {
        final current = state.valueOrNull ?? [];
        final updated = [project, ...current];
        _projectsSubject.add(updated);
        state = AsyncValue.data(updated);
        return true;
      },
    );
  }

  Future<bool> updateProject(String id, {String? name, String? description}) async {
    final result = await _repository.updateProject(id, name: name, description: description);
    return result.fold(
      (failure) => false,
      (updated) {
        final current = state.valueOrNull ?? [];
        final projects = current.map((p) => p.id == id ? updated : p).toList();
        _projectsSubject.add(projects);
        state = AsyncValue.data(projects);
        return true;
      },
    );
  }

  Future<bool> deleteProject(String id) async {
    final result = await _repository.deleteProject(id);
    return result.fold(
      (failure) => false,
      (_) {
        final current = state.valueOrNull ?? [];
        final projects = current.where((p) => p.id != id).toList();
        _projectsSubject.add(projects);
        state = AsyncValue.data(projects);
        return true;
      },
    );
  }

  @override
  void dispose() {
    _projectsSubject.close();
    super.dispose();
  }
}
