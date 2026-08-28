import 'package:flutter/material.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DreamApp());
}

class DreamApp extends StatelessWidget {
  const DreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Dream',
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}
