import '../../domain/entities/project_entity.dart';

class ProjectModel extends ProjectEntity {
  const ProjectModel({
    required super.id,
    required super.name,
    super.description,
    required super.creatorId,
    super.taskCount,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      creatorId: json['creator_id']?.toString() ?? '',
      taskCount: json['task_count'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'creator_id': creatorId,
  };
}

class ProjectCreateRequest {
  final String name;
  final String? description;

  const ProjectCreateRequest({required this.name, this.description});

  Map<String, dynamic> toJson() => {
    'name': name,
    if (description != null) 'description': description,
  };
}

class ProjectUpdateRequest {
  final String? name;
  final String? description;

  const ProjectUpdateRequest({this.name, this.description});

  Map<String, dynamic> toJson() => {
    if (name != null) 'name': name,
    if (description != null) 'description': description,
  };
}
