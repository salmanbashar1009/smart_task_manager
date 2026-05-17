import 'package:equatable/equatable.dart';

class ProjectEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String creatorId;
  final int? taskCount;

  const ProjectEntity({
    required this.id,
    required this.name,
    this.description,
    required this.creatorId,
    this.taskCount,
  });

  @override
  List<Object?> get props => [id, name, description, creatorId];
}
