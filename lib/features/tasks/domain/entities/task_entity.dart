import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String status;
  final String? projectId;
  final String? assigneeId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.projectId,
    this.assigneeId,
    this.createdAt,
    this.updatedAt,
  });

  TaskEntity copyWith({
    String? title,
    String? description,
    String? status,
    String? projectId,
    String? assigneeId,
  }) {
    return TaskEntity(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      assigneeId: assigneeId ?? this.assigneeId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, title, status, projectId, assigneeId];
}
