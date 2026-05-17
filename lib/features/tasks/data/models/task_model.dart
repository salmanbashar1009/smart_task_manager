import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    required super.status,
    super.projectId,
    super.assigneeId,
    super.createdAt,
    super.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      status: json['status'] ?? 'todo',
      projectId: json['project_id']?.toString(),
      assigneeId: json['assignee_id']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (description != null) 'description': description,
    'status': status,
    if (projectId != null) 'project_id': projectId,
    if (assigneeId != null) 'assignee_id': assigneeId,
  };
}

class TaskCreateRequest {
  final String title;
  final String? description;
  final String? status;
  final String? projectId;
  final String? assigneeId;

  const TaskCreateRequest({
    required this.title,
    this.description,
    this.status,
    this.projectId,
    this.assigneeId,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    if (description != null) 'description': description,
    if (status != null) 'status': status,
    if (projectId != null) 'project_id': projectId,
    if (assigneeId != null) 'assignee_id': assigneeId,
  };
}

class TaskUpdateRequest {
  final String? title;
  final String? description;
  final String? status;
  final String? projectId;
  final String? assigneeId;

  const TaskUpdateRequest({
    this.title,
    this.description,
    this.status,
    this.projectId,
    this.assigneeId,
  });

  Map<String, dynamic> toJson() => {
    if (title != null) 'title': title,
    if (description != null) 'description': description,
    if (status != null) 'status': status,
    if (projectId != null) 'project_id': projectId,
    if (assigneeId != null) 'assignee_id': assigneeId,
  };
}
