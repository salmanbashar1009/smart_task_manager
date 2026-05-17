import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/project_provider.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(projectsProvider.notifier).fetchProjects(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateProjectSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Project'),
      ),
      body: projects.when(
        loading: () => const LoadingWidget(message: 'Loading projects...'),
        error: (e, _) => AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.read(projectsProvider.notifier).fetchProjects(),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.folder_open_rounded,
              title: 'No projects yet',
              subtitle: 'Tap the button below to create your first project',
              action: AppButton(
                label: 'Create Project',
                icon: Icons.add_rounded,
                onPressed: () => _showCreateProjectSheet(context, ref),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, i) {
              final p = list[i];
              final accentColors = [
                AppColors.primaryDark, AppColors.accentPurple,
                AppColors.accentBlue, AppColors.accentOrange, AppColors.accentGreen,
              ];
              final color = accentColors[i % accentColors.length];
              return _ProjectCard(
                name: p.name,
                description: p.description,
                color: color,
                onTap: () => context.push('/project/${p.id}'),
                onDelete: () => _confirmDelete(context, ref, p.id, p.name),
                onEdit: () => _showEditProjectSheet(context, ref, p.id, p.name, p.description),
              ).animate()
                .fadeIn(delay: Duration(milliseconds: i * 60))
                .slideY(begin: 0.15);
            },
          );
        },
      ),
    );
  }

  void _showCreateProjectSheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ProjectFormSheet(
        title: 'New Project',
        nameController: nameCtrl,
        descController: descCtrl,
        formKey: formKey,
        onSubmit: () async {
          if (!formKey.currentState!.validate()) return;
          Navigator.pop(ctx);
          final ok = await ref.read(projectsProvider.notifier).createProject(
            nameCtrl.text.trim(),
            description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? 'Project created!' : 'Failed to create project'),
              backgroundColor: ok ? AppColors.success : AppColors.error,
            ));
          }
        },
      ),
    );
  }

  void _showEditProjectSheet(BuildContext context, WidgetRef ref,
      String id, String name, String? desc) {
    final nameCtrl = TextEditingController(text: name);
    final descCtrl = TextEditingController(text: desc ?? '');
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ProjectFormSheet(
        title: 'Edit Project',
        nameController: nameCtrl,
        descController: descCtrl,
        formKey: formKey,
        onSubmit: () async {
          if (!formKey.currentState!.validate()) return;
          Navigator.pop(ctx);
          await ref.read(projectsProvider.notifier).updateProject(
            id, name: nameCtrl.text.trim(), description: descCtrl.text.trim());
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project'),
        content: Text('Are you sure you want to delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(projectsProvider.notifier).deleteProject(id);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final String name;
  final String? description;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _ProjectCard({
    required this.name,
    this.description,
    required this.color,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.folder_rounded, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleSmall),
                  if (description != null && description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(description!,
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, size: 20,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_rounded, size: 18), SizedBox(width: 8), Text('Edit')])),
                const PopupMenuItem(value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AppColors.error))])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectFormSheet extends StatelessWidget {
  final String title;
  final TextEditingController nameController;
  final TextEditingController descController;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;

  const _ProjectFormSheet({
    required this.title,
    required this.nameController,
    required this.descController,
    required this.formKey,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Project Name',
              hint: 'e.g. Website Redesign',
              controller: nameController,
              prefixIcon: Icons.folder_outlined,
              validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Description (optional)',
              hint: 'What is this project about?',
              controller: descController,
              prefixIcon: Icons.notes_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            AppButton(label: title, onPressed: onSubmit),
          ],
        ),
      ),
    );
  }
}
