import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';
import 'package:portfolio/screens/admin_panel.dart';

/// Entry point for the local admin tools (`flutter run -t lib/main_admin.dart`).
/// Kept separate from `main.dart` so the public build never compiles the
/// admin screens; it needs the FastAPI backend and is never deployed.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final initialPath = Uri.base.path;
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portfolio admin',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: initialPath.startsWith('/admin/') && initialPath != '/admin/login'
          ? AdminPanel(section: initialPath.split('/').last)
          : const AdminLoginPage(),
      onGenerateRoute: (settings) {
        final name = settings.name ?? '/';
        if (name.startsWith('/admin/') && name != '/admin/login') {
          return MaterialPageRoute(
              builder: (_) => AdminPanel(section: name.split('/').last));
        }
        return MaterialPageRoute(builder: (_) => const AdminLoginPage());
      },
    ),
  );
}
