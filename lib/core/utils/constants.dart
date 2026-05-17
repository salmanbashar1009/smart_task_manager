class AppConstants {
  static const String appName = 'TaskFlow';
  static const String tokenKey = 'auth_token';
  static const String userKey = 'current_user';
  static const String themeModeKey = 'theme_mode';

  // API Endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String projects = '/api/projects/';
  static const String tasks = '/api/tasks/';
  static const String comments = '/api/tasks/{task_id}/comments/';

  // Task Statuses
  static const List<String> taskStatuses = ['todo', 'in_progress', 'review', 'done'];

  static String taskStatusLabel(String status) {
    switch (status) {
      case 'todo': return 'To Do';
      case 'in_progress': return 'In Progress';
      case 'review': return 'In Review';
      case 'done': return 'Done';
      default: return status;
    }
  }
}
