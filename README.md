# SiteSupervisor

SiteSupervisor is a mobile-first, responsive construction site management and collaboration application built with Flutter inside the Common Template repository.

## Features
- **Authentication & Role Management**: Registration, login, session persistence, password reset request, profile editing, and roles (`Project Administrator`, `Site Manager`, `Site Supervisor`, `Team Member`).
- **Project Management & Workspaces**: Create/edit projects, filter by status, and open dedicated project workspaces.
- **Task Management & Progress Tracking**: Task CRUD, priorities, statuses, `0%–100%` progress tracking, and project-level completion bars.
- **Workforce & Daily Attendance**: Worker directory, active/inactive status, and duplicate-safe daily attendance tracking.
- **Material Inventory & Usage**: Stock management, consumption history, validation against negative/excessive quantities, and automatic low-stock alerts.
- **Site Photo Gallery & Progress Feed**: Photo grid by activity category, progress updates, likes, and comments.
- **Team Messaging & Announcements**: Team chat and official vs. discussion announcements.
- **Centralized Notifications**: Unread indicators and mark-all-read support.
- **Daily Progress Reports & PDF Export**: Automated daily report generation from live project data with A4 PDF export (`pdf` & `printing`).
- **Global Search, Offline Sync & Analytics**: Cross-module search, offline change queue, and project analytics.

## Folder Structure (`Source-Code/lib/`)
- `core/config/` — Environment configuration (`EnvConfig`, no hardcoded secrets)
- `core/theme/` — Material 3 light & dark themes (`AppColors`, `AppTheme`)
- `models/` — `UserProfile`, `Project`, `SiteTask`, `Worker`, `AttendanceRecord`, `MaterialItem`, `MaterialUsage`, `SitePhoto`, `ProgressPost`, `ChatMessage`, `Announcement`, `DailyReport`, `AppNotification`
- `services/` — `AuthService`, `DatabaseService`, `PdfReportService`, `SyncService`
- `widgets/` — Reusable buttons, inputs, cards, state views, and responsive `AppShell`
- `features/` — Modular screens (`auth`, `dashboard`, `projects`, `tasks`, `workforce`, `materials`, `feed`, `chat`, `reports`, `notifications`, `search`, `analytics`)

## Setup, Test & Build
Run all commands from `Common-Template/Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter build apk --release
```

## Known Limitations
- `flutter` CLI was not available in the sandbox environment PATH, so `flutter analyze`, `flutter test`, and release builds should be executed in a local environment with Flutter SDK installed.
- Cloud backend URLs (`SITESUPERVISOR_API_URL`, `SITESUPERVISOR_STORAGE_BUCKET`) are configured via `--dart-define` environment variables; without them, the app persists data locally via `shared_preferences`.
