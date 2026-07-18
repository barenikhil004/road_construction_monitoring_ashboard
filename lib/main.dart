import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

import 'core/providers/core_providers.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'data/repositories/project_repository.dart';
import 'features/projects/providers/projects_provider.dart';
import 'features/projects/providers/projects_filter_provider.dart';
import 'features/notifications/providers/notifications_provider.dart';
import 'features/authority_performance/providers/authority_performance_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>(
          create: (_) => StorageService(prefs),
        ),
        Provider<Dio>(
          create: (_) => Dio(),
        ),
        ProxyProvider2<StorageService, Dio, ProjectRepository>(
          update: (context, storage, dio, previous) => ProjectRepositoryImpl(storage, dio),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (context) => ThemeProvider(context.read<StorageService>()),
        ),
        ChangeNotifierProxyProvider<ProjectRepository, ProjectsProvider>(
          create: (context) => ProjectsProvider(context.read<ProjectRepository>()),
          update: (context, repo, prev) => prev ?? ProjectsProvider(repo),
        ),
        ChangeNotifierProvider<ProjectsFilterProvider>(
          create: (_) => ProjectsFilterProvider(),
        ),
        ChangeNotifierProxyProvider<ProjectRepository, NotificationsProvider>(
          create: (context) => NotificationsProvider(context.read<ProjectRepository>()),
          update: (context, repo, prev) => prev ?? NotificationsProvider(repo),
        ),
        ChangeNotifierProvider<AuthorityPerformanceProvider>(
          create: (_) => AuthorityPerformanceProvider(),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp.router(
      title: 'GovRoad Monitor',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
