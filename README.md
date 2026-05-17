# TaskFlow – Smart Task Manager

A modern Flutter task management app built with clean architecture, Riverpod, fpdart, and RxDart.

---

## ✨ Features

- 🔐 JWT Authentication (Login & Register)
- 📁 Project Management (CRUD)
- ✅ Task Management with status tracking
- 💬 Comment system per task
- 🌙 Dark (default) & ☀️ Light theme
- 📊 Dashboard with live stats
- 🎨 Modern indigo/slate design system
- ✨ Flutter Animate micro-interactions
- 🔄 Pull-to-refresh everywhere

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── error/          # AppFailure types (fpdart Either)
│   ├── network/        # Dio ApiClient with interceptors
│   ├── router/         # GoRouter with auth redirect
│   ├── theme/          # AppTheme (dark+light) + ThemeProvider
│   ├── utils/          # Constants, Logger
│   └── widgets/        # Shared UI components
│
├── features/
│   ├── auth/           # Login, Register, JWT storage
│   ├── dashboard/      # Stats overview
│   ├── projects/       # Project CRUD
│   ├── tasks/          # Task CRUD + Kanban tabs
│   ├── comments/       # Comment CRUD per task
│   └── profile/        # User info + theme toggle
│
├── main.dart           # App entry point
└── main_shell.dart     # Bottom nav shell
```

### Layer pattern per feature:
```
data/
  models/        ← JSON serialization
  repositories/  ← API calls (Dio), returns Either<Failure, T>
domain/
  entities/      ← Pure Dart classes (Equatable)
  repositories/  ← Abstract interfaces
presentation/
  providers/     ← Riverpod StateNotifier + RxDart BehaviorSubject
  pages/         ← UI screens
  widgets/       ← Feature-specific widgets
```

---

## 🚀 Setup

### Prerequisites
- Flutter SDK ≥ 3.10.0
- Dart ≥ 3.0.0
- Backend running at `http://127.0.0.1:8000`

### Install & Run

```bash
# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

### Backend URL
Edit `lib/core/network/api_client.dart`:
```dart
const String _baseUrl = 'http://YOUR_API_URL';
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `fpdart` | Functional programming (Either, Option) |
| `rxdart` | Reactive streams (BehaviorSubject) |
| `dio` | HTTP client |
| `go_router` | Navigation |
| `flutter_animate` | Animations |
| `flutter_secure_storage` | JWT token storage |
| `google_fonts` | Plus Jakarta Sans typography |
| `shared_preferences` | Theme persistence |

---

## 🎨 Design System

### Dark Theme (Default)
- Background: `#0F172A` (deep slate blue)
- Surface: `#1E293B`
- Primary: `#6366F1` (indigo)

### Light Theme
- Background: `#F8FAFC`
- Surface: `#FFFFFF`
- Primary: `#4F46E5`

### Task Status Colors
| Status | Color |
|---|---|
| To Do | `#64748B` slate |
| In Progress | `#3B82F6` blue |
| Review | `#A855F7` purple |
| Done | `#22C55E` green |

---

## 🔌 API Endpoints Used

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/auth/register` | Register user |
| POST | `/api/auth/login` | Login (returns JWT) |
| GET/POST | `/api/projects/` | List / Create projects |
| PATCH/DELETE | `/api/projects/{id}` | Update / Delete project |
| GET/POST | `/api/tasks/` | List / Create tasks |
| PATCH/DELETE | `/api/tasks/{id}` | Update / Delete task |
| GET/POST | `/api/tasks/{id}/comments/` | Comments per task |
