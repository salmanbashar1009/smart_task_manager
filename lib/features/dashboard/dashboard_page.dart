import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/shared_widgets.dart';
import '../auth/presentation/providers/auth_provider.dart';
import '../projects/presentation/providers/project_provider.dart';
import '../tasks/presentation/providers/task_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final projects = ref.watch(projectsProvider);
    final tasks = ref.watch(tasksProvider);
    final tasksByStatus = ref.watch(tasksByStatusProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final theme = Theme.of(context);

    final totalTasks = tasks.valueOrNull?.length ?? 0;
    final doneTasks = tasksByStatus['done']?.length ?? 0;
    final inProgressTasks = tasksByStatus['in_progress']?.length ?? 0;
    final reviewTasks = tasksByStatus['review']?.length ?? 0;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Good ${_greeting()}! 👋',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
            Text(user?.email.split('@').first ?? 'User',
              style: theme.textTheme.titleMedium),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => ref.read(themeProvider.notifier).toggle(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(projectsProvider.notifier).fetchProjects();
          ref.read(tasksProvider.notifier).fetchTasks();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero summary card
              GradientCard(
                startColor: primary,
                endColor: AppColors.accentPurple,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.insights_rounded, color: Colors.white70, size: 20),
                      const SizedBox(width: 8),
                      Text('Overview', style: theme.textTheme.labelLarge
                        ?.copyWith(color: Colors.white70)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      _summaryItem('$totalTasks', 'Total Tasks'),
                      const SizedBox(width: 28),
                      _summaryItem('$doneTasks', 'Completed'),
                      const SizedBox(width: 28),
                      _summaryItem('${projects.valueOrNull?.length ?? 0}', 'Projects'),
                    ]),
                    if (totalTasks > 0) ...[
                      const SizedBox(height: 16),
                      Text('${((doneTasks / totalTasks) * 100).toStringAsFixed(0)}% complete',
                        style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: doneTasks / totalTasks,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ],
                ),
              ).animate().fadeIn().slideY(begin: -0.1),

              const SizedBox(height: 28),

              SectionHeader(title: 'TASK STATUS'),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _statusCard(context, 'In Progress', inProgressTasks,
                  AppColors.statusInProgress, Icons.refresh_rounded, isDark)),
                const SizedBox(width: 12),
                Expanded(child: _statusCard(context, 'In Review', reviewTasks,
                  AppColors.statusReview, Icons.search_rounded, isDark)),
              ]).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

              const SizedBox(height: 28),
              SectionHeader(title: 'RECENT PROJECTS'),
              const SizedBox(height: 12),
              projects.when(
                loading: () => const LoadingWidget(),
                error: (e, _) => AppErrorWidget(message: e.toString()),
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.folder_open_rounded,
                      title: 'No projects yet',
                      subtitle: 'Head to Projects to create one');
                  }
                  return Column(
                    children: list.take(3).toList().asMap().entries.map((e) {
                      final colors = [AppColors.primaryDark, AppColors.accentPurple, AppColors.accentBlue];
                      return _projectTile(context, e.value.name, e.value.description,
                        colors[e.key % colors.length], isDark)
                          .animate().fadeIn(delay: Duration(milliseconds: 150 + e.key * 60))
                          .slideX(begin: 0.1);
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 28),
              SectionHeader(title: 'RECENT TASKS'),
              const SizedBox(height: 12),
              tasks.when(
                loading: () => const LoadingWidget(),
                error: (e, _) => AppErrorWidget(message: e.toString()),
                data: (list) {
                  if (list.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.check_circle_outline_rounded,
                      title: 'No tasks yet',
                      subtitle: 'Head to Tasks to create one');
                  }
                  return Column(
                    children: list.take(5).toList().asMap().entries.map((e) {
                      return _taskTile(context, e.value.title, e.value.status, isDark)
                          .animate().fadeIn(delay: Duration(milliseconds: 200 + e.key * 60))
                          .slideX(begin: 0.1);
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryItem(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: const TextStyle(
        color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
    ],
  );

  Widget _statusCard(BuildContext ctx, String label, int count,
      Color color, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 12),
        Text('$count', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800,
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
        Text(label, style: TextStyle(fontSize: 12,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
      ]),
    );
  }

  Widget _projectTile(BuildContext ctx, String name, String? desc,
      Color color, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.folder_rounded, color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(ctx).textTheme.titleSmall),
            if (desc != null && desc.isNotEmpty)
              Text(desc, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
          ],
        )),
        Icon(Icons.chevron_right_rounded, size: 18,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
      ]),
    );
  }

  Widget _taskTile(BuildContext ctx, String title, String status, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(children: [
        Icon(
          status == 'done'
            ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: AppColors.taskStatusColor(status), size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(title,
          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
            decoration: status == 'done' ? TextDecoration.lineThrough : null,
            color: status == 'done'
              ? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted) : null),
          maxLines: 1, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        StatusBadge(status: status, small: true),
      ]),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}
