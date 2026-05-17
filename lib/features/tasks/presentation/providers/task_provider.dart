import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import '../../../../core/network/api_client.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ApiClient.instance);
});

final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<TaskEntity>>>((ref) {
  return TasksNotifier(ref.watch(taskRepositoryProvider));
});

final taskFilterProvider = StateProvider<String?>((ref) => null);

final filteredTasksProvider = Provider<AsyncValue<List<TaskEntity>>>((ref) {
  final tasks = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterProvider);
  return tasks.whenData((list) =>
    filter == null ? list : list.where((t) => t.status == filter).toList(),
  );
});

final tasksByStatusProvider = Provider<Map<String, List<TaskEntity>>>((ref) {
  final tasks = ref.watch(tasksProvider).valueOrNull ?? [];
  final Map<String, List<TaskEntity>> grouped = {
    'todo': [],
    'in_progress': [],
    'review': [],
    'done': [],
  };
  for (final task in tasks) {
    grouped[task.status]?.add(task);
  }
  return grouped;
});

class TasksNotifier extends StateNotifier<AsyncValue<List<TaskEntity>>> {
  final TaskRepository _repository;
  final BehaviorSubject<List<TaskEntity>> _tasksSubject = BehaviorSubject.seeded([]);

  TasksNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchTasks();
  }

  Stream<List<TaskEntity>> get tasksStream => _tasksSubject.stream;

  Stream<List<TaskEntity>> tasksByStatusStream(String status) =>
      _tasksSubject.map((tasks) => tasks.where((t) => t.status == status).toList());

  Future<void> fetchTasks({String? status, String? projectId}) async {
    state = const AsyncValue.loading();
    final result = await _repository.getTasks(status: status, projectId: projectId);
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (tasks) {
        _tasksSubject.add(tasks);
        state = AsyncValue.data(tasks);
      },
    );
  }

  Future<bool> createTask({
    required String title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  }) async {
    final result = await _repository.createTask(
      title: title,
      description: description,
      status: status ?? 'todo',
      projectId: projectId,
      assigneeId: assigneeId,
    );
    return result.fold(
      (_) => false,
      (task) {
        final current = state.valueOrNull ?? [];
        final updated = [task, ...current];
        _tasksSubject.add(updated);
        state = AsyncValue.data(updated);
        return true;
      },
    );
  }

  Future<bool> updateTask(String id, {
    String? title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  }) async {
    final result = await _repository.updateTask(id,
      title: title, description: description, status: status,
      projectId: projectId, assigneeId: assigneeId,
    );
    return result.fold(
      (_) => false,
      (updated) {
        final current = state.valueOrNull ?? [];
        final tasks = current.map((t) => t.id == id ? updated : t).toList();
        _tasksSubject.add(tasks);
        state = AsyncValue.data(tasks);
        return true;
      },
    );
  }

  Future<bool> deleteTask(String id) async {
    final result = await _repository.deleteTask(id);
    return result.fold(
      (_) => false,
      (_) {
        final current = state.valueOrNull ?? [];
        final tasks = current.where((t) => t.id != id).toList();
        _tasksSubject.add(tasks);
        state = AsyncValue.data(tasks);
        return true;
      },
    );
  }

  @override
  void dispose() {
    _tasksSubject.close();
    super.dispose();
  }
}
