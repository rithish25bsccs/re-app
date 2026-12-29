import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'widgets/app_shell.dart';
import 'widgets/app_states.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SiteSupervisorApp());
}

class SiteSupervisorApp extends StatefulWidget {
  const SiteSupervisorApp({super.key});

  @override
  State<SiteSupervisorApp> createState() => _SiteSupervisorAppState();
}

class _SiteSupervisorAppState extends State<SiteSupervisorApp> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();

  @override
  void dispose() {
    _authService.dispose();
    _databaseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiteSupervisor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: AnimatedBuilder(
        animation: Listenable.merge([_authService, _databaseService]),
        builder: (context, _) {
          if (_authService.isLoading || !_databaseService.isLoaded) {
            return const Scaffold(body: LoadingState(message: 'Restoring session...'));
          }
          if (!_authService.isAuthenticated) {
            return LoginScreen(authService: _authService);
          }
          return AppShell(
            authService: _authService,
            databaseService: _databaseService,
          );
        },
      ),
    );
  }
}
