# SiteSupervisor

## 1. APP NAME
**SiteSupervisor** — Construction Site Management & Collaboration Application

## 2. DESCRIPTION
SiteSupervisor is a mobile-first, responsive construction site management and team collaboration application built with Flutter. It combines structured project tracking, workforce attendance, material inventory, and automated daily progress reporting with team messaging and visual site updates in one unified platform.

## 3. 5 FEATURES
1. **Project & Task Management**: Create construction projects, open dedicated project workspaces, assign tasks with priorities/statuses, and track `0%–100%` completion.
2. **Workforce & Daily Attendance**: Manage site workers by role/department and record daily attendance (Present, Absent, Approved Leave) with duplicate prevention.
3. **Material Inventory & Stock Alerts**: Track construction materials (cement, steel, sand, etc.), record daily consumption, and trigger automatic low-stock alerts.
4. **Site Feed, Team Chat & Announcements**: Publish visual site progress updates, chat with the project team, and post official announcements.
5. **Automated Daily Reports & PDF Export**: Generate structured daily construction progress reports from live project data and export them as printable A4 PDFs.

## 4. SEQUENCE OF CODING
1. **Foundation & Design System**: Configured `pubspec.yaml`, Material 3 light/dark themes (`AppTheme`, `AppColors`), and reusable UI components (`AppCard`, `StatCard`, `PrimaryButton`, `AppTextField`).
2. **Navigation & Authentication**: Built responsive navigation (`NavigationBar` for mobile, `NavigationRail` for wide screens) and `AuthService` with role-based profiles (`Admin`, `Site Manager`, `Site Supervisor`, `Team Member`).
3. **Database & Core Operations**: Created data models (`Project`, `SiteTask`, `Worker`, `AttendanceRecord`, `MaterialItem`, `MaterialUsage`) and `DatabaseService` for persistent storage.
4. **Collaboration & Reporting**: Implemented `SiteFeedScreen`, `TeamChatScreen`, `NotificationsScreen`, `ReportsScreen`, and `PdfReportService`.
5. **Search, Sync, Analytics & QA**: Added `GlobalSearchScreen`, `SyncService`, `AnalyticsScreen`, unit/widget tests (`flutter test`), and release APK build (`flutter build apk --release`).

## 5. TECHNICAL ASPECTS
- **Framework**: Flutter 3.50.4 (Dart 3.14.4), Material 3
- **Platforms**: Android (`app-release.apk`) & Web
- **Packages**: `shared_preferences` (local persistence), `intl` (date formatting), `pdf` & `printing` (A4 PDF generation)
- **Architecture**: Feature-first modular structure (`core/`, `models/`, `services/`, `widgets/`, `features/`)
- **Testing**: `flutter_test` unit and widget tests (`5/5` passing)

## 6. OUTCOMES
- Replaced fragmented paper logs and scattered chat threads with a single construction-site workspace.
- Automated daily progress report generation and PDF export, reducing manual reporting effort.
- Verified with `flutter analyze` (0 errors), `flutter test` (5/5 passing), and a compiled release APK (`sitesupervisor-1.0.0.apk`, 51.5 MB).

## 7. HOW IT REACHES THE END USER
- **Android**: Distributed via the compiled release APK (`apk/sitesupervisor-1.0.0.apk`) for direct installation on site supervisors' and engineers' Android devices.
- **Web**: Can be hosted or run locally (`flutter run -d chrome --web-port=8080`) for desktop/tablet access by project managers.
- **Source Repository**: Versioned and shared via GitHub (`https://github.com/rithish25bsccs/re-app.git`, branch `sitesupervisor`).

## 8. WORKFLOW
1. **Sign In / Register** → Select role and access assigned projects.
2. **Select or Create Project** → Open the Project Workspace.
3. **Daily Site Operations** → Update task progress, mark worker attendance, and record material usage.
4. **Collaborate** → Share site photos/updates in the Feed and coordinate in Team Chat.
5. **Generate & Export Report** → Create the Daily Progress Report and export/share as PDF.

## 9. FEATURE ENHANCEMENT
- **Cloud Backend Sync**: Connect `EnvConfig` (`SITESUPERVISOR_API_URL`) to a live REST/Firebase backend for multi-device real-time sync.
- **Camera & GPS Tagging**: Capture site photos directly from the device camera with automatic GPS coordinates and timestamps.
- **Role-Based Push Notifications**: Add Firebase Cloud Messaging (FCM) for instant alerts on low stock, task deadlines, and official announcements.
