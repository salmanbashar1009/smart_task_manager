import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rxdart/rxdart.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/api_client.dart';
import 'data/models/comment_model.dart';
import 'domain/entities/comment_entity.dart';


// Repository interface
abstract class CommentRepository {
  AppFuture<List<CommentEntity>> getComments(String taskId);
  AppFuture<CommentEntity> createComment(String taskId, String content);
  AppFuture<CommentEntity> updateComment(String taskId, String commentId, String content);
  AppFuture<Unit> deleteComment(String taskId, String commentId);
}

// Repository implementation
class CommentRepositoryImpl implements CommentRepository {
  final ApiClient _apiClient;
  CommentRepositoryImpl(this._apiClient);

  String _commentsPath(String taskId) => '/api/tasks/$taskId/comments/';

  @override
  AppFuture<List<CommentEntity>> getComments(String taskId) async {
    try {
      final response = await _apiClient.dio.get(_commentsPath(taskId));
      final data = response.data as List? ?? [];
      return right(data.map((e) => CommentModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<CommentEntity> createComment(String taskId, String content) async {
    try {
      final response = await _apiClient.dio.post(
        _commentsPath(taskId),
        data: {'content': content},
      );
      return right(CommentModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<CommentEntity> updateComment(String taskId, String commentId, String content) async {
    try {
      final response = await _apiClient.dio.patch(
        '${_commentsPath(taskId)}$commentId',
        data: {'content': content},
      );
      return right(CommentModel.fromJson(response.data));
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  AppFuture<Unit> deleteComment(String taskId, String commentId) async {
    try {
      await _apiClient.dio.delete('${_commentsPath(taskId)}$commentId');
      return right(unit);
    } on DioException catch (e) {
      return left(mapDioError(e));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}

// Provider
final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  return CommentRepositoryImpl(ApiClient.instance);
});

final commentsProvider = StateNotifierProviderFamily<CommentsNotifier, AsyncValue<List<CommentEntity>>, String>(
  (ref, taskId) => CommentsNotifier(ref.watch(commentRepositoryProvider), taskId),
);

class CommentsNotifier extends StateNotifier<AsyncValue<List<CommentEntity>>> {
  final CommentRepository _repository;
  final String taskId;
  final BehaviorSubject<List<CommentEntity>> _subject = BehaviorSubject.seeded([]);

  CommentsNotifier(this._repository, this.taskId) : super(const AsyncValue.loading()) {
    fetchComments();
  }

  Stream<List<CommentEntity>> get commentsStream => _subject.stream;

  Future<void> fetchComments() async {
    final result = await _repository.getComments(taskId);
    result.fold(
      (f) => state = AsyncValue.error(f, StackTrace.current),
      (list) {
        _subject.add(list);
        state = AsyncValue.data(list);
      },
    );
  }

  Future<bool> addComment(String content) async {
    final result = await _repository.createComment(taskId, content);
    return result.fold((_) => false, (c) {
      final updated = [...(state.valueOrNull ?? []), c];
      _subject.add(updated);
      state = AsyncValue.data(updated);
      return true;
    });
  }

  Future<bool> updateComment(String commentId, String content) async {
    final result = await _repository.updateComment(taskId, commentId, content);
    return result.fold((_) => false, (c) {
      final updated = (state.valueOrNull ?? []).map((x) => x.id == commentId ? c : x).toList();
      _subject.add(updated);
      state = AsyncValue.data(updated);
      return true;
    });
  }

  Future<bool> deleteComment(String commentId) async {
    final result = await _repository.deleteComment(taskId, commentId);
    return result.fold((_) => false, (_) {
      final updated = (state.valueOrNull ?? []).where((x) => x.id != commentId).toList();
      _subject.add(updated);
      state = AsyncValue.data(updated);
      return true;
    });
  }

  @override
  void dispose() {
    _subject.close();
    super.dispose();
  }
}
