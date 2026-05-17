import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/task_provider.dart';
import '../../../projects/presentation/providers/project_provider.dart';

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});
  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabs = const ['All', 'To Do', 'In Progress', 'Review', 'Done'];
  final _statuses = [null, 'todo', 'in_progress', 'review', 'done'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) return;
      ref.read(taskFilterProvider.notifier).state = _statuses[_tabController.index];
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = ref.watch(filteredTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorColor: Theme.of(context).colorScheme.primary,
          dividerHeight: 0,
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 13),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTaskSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: filteredTasks.when(
        loading: () => const LoadingWidget(message: 'Loading tasks...'),
        error: (e, _) => AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.read(tasksProvider.notifier).fetchTasks(),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.check_circle_outline_rounded,
              title: 'No tasks found',
              subtitle: 'Create a task to start tracking your work',
              action: AppButton(
                label: 'Create Task',
                icon: Icons.add_rounded,
                onPressed: () => _showCreateTaskSheet(context, ref),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final task = list[i];
              return TaskCard(
                task: task,
                onTap: () => _showTaskDetail(context, ref, task),
                onStatusChange: (status) =>
                    ref.read(tasksProvider.notifier).updateTask(task.id, status: status),
                onDelete: () => ref.read(tasksProvider.notifier).deleteTask(task.id),
              ).animate()
                .fadeIn(delay: Duration(milliseconds: i * 50))
                .slideY(begin: 0.1);
            },
          );
        },
      ),
    );
  }

  void _showCreateTaskSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _TaskFormSheet(
        onSubmit: (title, desc, status, projectId) async {
          Navigator.pop(ctx);
          final ok = await ref.read(tasksProvider.notifier).createTask(
            title: title, description: desc, status: status, projectId: projectId);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? 'Task created!' : 'Failed to create task'),
              backgroundColor: ok ? AppColors.success : AppColors.error,
            ));
          }
        },
      ),
    );
  }

  void _showTaskDetail(BuildContext context, WidgetRef ref, dynamic task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        builder: (_, controller) =>
            _TaskDetailSheet(task: task, scrollController: controller),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final dynamic task;
  final VoidCallback onTap;
  final Function(String) onStatusChange;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onStatusChange,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = AppColors.taskStatusColor(task.status as String);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(task.title as String,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert_rounded, size: 18,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                        onSelected: (v) {
                          if (v == 'delete') onDelete();
                          else onStatusChange(v);
                        },
                        itemBuilder: (_) => [
                          _statusItem('todo', 'To Do'),
                          _statusItem('in_progress', 'In Progress'),
                          _statusItem('review', 'Review'),
                          _statusItem('done', 'Done'),
                          const PopupMenuDivider(),
                          const PopupMenuItem(value: 'delete',
                            child: Row(children: [
                              Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: AppColors.error)),
                            ])),
                        ],
                      ),
                    ],
                  ),
                  if ((task.description as String?)?.isNotEmpty == true) ...[
                    const SizedBox(height: 6),
                    Text(task.description as String,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      StatusBadge(status: task.status as String, small: true),
                      const Spacer(),
                      if (task.createdAt != null)
                        Text(_fmt(task.createdAt as DateTime),
                          style: TextStyle(fontSize: 11,
                            color: isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _statusItem(String value, String label) => PopupMenuItem(
    value: value,
    child: Row(children: [
      Container(width: 8, height: 8,
        decoration: BoxDecoration(
          color: AppColors.taskStatusColor(value), shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(label),
    ]),
  );

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

// ── Task Form Sheet ────────────────────────────────────────────────────────
class _TaskFormSheet extends ConsumerStatefulWidget {
  final Function(String title, String? desc, String status, String? projectId) onSubmit;
  const _TaskFormSheet({required this.onSubmit});
  @override
  ConsumerState<_TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends ConsumerState<_TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _status = 'todo';
  String? _projectId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];

    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('New Task', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context)),
              ]),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Task Title',
                hint: 'What needs to be done?',
                controller: _titleCtrl,
                prefixIcon: Icons.check_circle_outline_rounded,
                validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Description (optional)',
                hint: 'Add more details...',
                controller: _descCtrl,
                prefixIcon: Icons.notes_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 14),
              Text('Status', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['todo', 'in_progress', 'review', 'done'].map((s) {
                    final selected = _status == s;
                    final color = AppColors.taskStatusColor(s);
                    return GestureDetector(
                      onTap: () => setState(() => _status = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? color.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? color : color.withOpacity(0.3),
                            width: selected ? 1.5 : 1),
                        ),
                        child: Text(_statusLabel(s),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                            color: selected ? color : color.withOpacity(0.6))),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (projects.isNotEmpty) ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _projectId,
                  hint: const Text('Select Project (optional)'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.folder_outlined, size: 20)),
                  items: projects.map((p) => DropdownMenuItem(
                    value: p.id, child: Text(p.name))).toList(),
                  onChanged: (v) => setState(() => _projectId = v),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(
                label: 'Create Task',
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  widget.onSubmit(
                    _titleCtrl.text.trim(),
                    _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
                    _status,
                    _projectId,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'todo': return 'To Do';
      case 'in_progress': return 'In Progress';
      case 'review': return 'Review';
      case 'done': return 'Done';
      default: return s;
    }
  }
}

// ── Task Detail Sheet ──────────────────────────────────────────────────────
class _TaskDetailSheet extends StatefulWidget {
  final dynamic task;
  final ScrollController scrollController;
  const _TaskDetailSheet({required this.task, required this.scrollController});
  @override
  State<_TaskDetailSheet> createState() => _TaskDetailSheetState();
}

class _TaskDetailSheetState extends State<_TaskDetailSheet> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkElevated : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                Row(children: [
                  StatusBadge(status: task.status as String),
                  const Spacer(),
                  if (task.createdAt != null)
                    Text('${(task.createdAt as DateTime).day}/${(task.createdAt as DateTime).month}/${(task.createdAt as DateTime).year}',
                      style: TextStyle(fontSize: 12,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                ]),
                const SizedBox(height: 16),
                Text(task.title as String,
                  style: Theme.of(context).textTheme.headlineSmall),
                if ((task.description as String?)?.isNotEmpty == true) ...[
                  const SizedBox(height: 12),
                  Text(task.description as String,
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      height: 1.6, fontSize: 14)),
                ],
                const SizedBox(height: 24),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                const SizedBox(height: 16),
                Text('Comments', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _commentCtrl,
                      decoration: InputDecoration(
                        hintText: 'Add a comment...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12)),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () {
                        if (_commentCtrl.text.trim().isNotEmpty) _commentCtrl.clear();
                      },
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
