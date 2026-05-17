import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/shared_widgets.dart';
import '../auth/presentation/providers/auth_provider.dart';
import '../projects/presentation/providers/project_provider.dart';
import '../tasks/presentation/providers/task_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final projects = ref.watch(projectsProvider).valueOrNull ?? [];
    final tasks = ref.watch(tasksProvider).valueOrNull ?? [];
    final doneTasks = tasks.where((t) => t.status == 'done').length;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
        child: Column(
          children: [
            GradientCard(
              startColor: primary,
              endColor: AppColors.accentPurple,
              child: Row(children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withOpacity(0.25),
                  child: Text(
                    user?.email.isNotEmpty == true ? user!.email[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.email.split('@').first ?? 'User',
                      style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(user?.email ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                )),
              ]),
            ).animate().fadeIn().slideY(begin: -0.1),

            const SizedBox(height: 20),

            Row(children: [
              Expanded(child: _statCard(context, '${projects.length}', 'Projects',
                Icons.folder_rounded, AppColors.accentBlue)),
              const SizedBox(width: 12),
              Expanded(child: _statCard(context, '${tasks.length}', 'Total',
                Icons.list_alt_rounded, primary)),
              const SizedBox(width: 12),
              Expanded(child: _statCard(context, '$doneTasks', 'Done',
                Icons.check_circle_rounded, AppColors.success)),
            ]).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 28),
            _label(context, 'PREFERENCES'),
            const SizedBox(height: 10),
            _tile(context,
              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              title: 'Theme',
              subtitle: isDark ? 'Dark mode' : 'Light mode',
              trailing: Switch.adaptive(
                value: isDark,
                onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
                activeColor: primary,
              ),
            ).animate().fadeIn(delay: 140.ms),

            const SizedBox(height: 24),
            _label(context, 'ACCOUNT'),
            const SizedBox(height: 10),
            _tile(context,
              icon: Icons.mail_outline_rounded,
              title: 'Email', subtitle: user?.email ?? '—')
            .animate().fadeIn(delay: 170.ms),
            const SizedBox(height: 10),
            _tile(context,
              icon: Icons.info_outline_rounded,
              title: 'App Version', subtitle: '1.0.0')
            .animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 28),
            AppButton(
              label: 'Sign Out',
              outlined: true,
              icon: Icons.logout_rounded,
              color: AppColors.error,
              onPressed: () async {
                await ref.read(authStateProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ).animate().fadeIn(delay: 240.ms),
          ],
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String value, String label,
      IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
        Text(label, style: TextStyle(fontSize: 11,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
          textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _tile(BuildContext context, {
    required IconData icon, required String title,
    required String subtitle, Widget? trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: primary),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
            Text(subtitle, style: TextStyle(fontSize: 12,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
          ],
        )),
        if (trailing != null) trailing,
      ]),
    );
  }

  Widget _label(BuildContext context, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: TextStyle(
        fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1,
        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
    );
  }
}
