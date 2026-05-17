// ── Entity ──────────────────────────────────────────────────────────────────
import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String content;
  final String taskId;
  final String userId;
  final DateTime? createdAt;

  const CommentEntity({
    required this.id,
    required this.content,
    required this.taskId,
    required this.userId,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, content, taskId, userId];
}
