import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/project_provider.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/pages/tasks_page.dart';

class ProjectDetailPage extends ConsumerWidget {
  final String projectId;
  const ProjectDetailPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];
    final project = projects.where((p) => p.id == projectId).firstOrNull;
    final allTasks = ref.watch(tasksProvider).valueOrNull ?? [];
    final projectTasks = allTasks.where((t) => t.projectId == projectId).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(project?.name ?? 'Project'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: projectTasks.isEmpty
          ? EmptyStateWidget(
              icon: Icons.check_circle_outline_rounded,
              title: 'No tasks in this project',
              subtitle: 'Create tasks and assign them to this project',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
              itemCount: projectTasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final task = projectTasks[i];
                return TaskCard(
                  task: task,
                  onTap: () {},
                  onStatusChange: (status) => ref.read(tasksProvider.notifier)
                      .updateTask(task.id, status: status),
                  onDelete: () => ref.read(tasksProvider.notifier).deleteTask(task.id),
                ).animate().fadeIn(delay: Duration(milliseconds: i * 50));
              },
            ),
    );
  }
}
