import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/providers/settings_providers.dart';
import 'features/dashboard/utils/dashboard_utils.dart';

class PennyWiseApp extends ConsumerWidget {
  const PennyWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsProvider);
    final accent = settings.accentColor;

    AppConfig.currencySymbol = settings.currencySymbol;

    return MaterialApp.router(
      title: 'PennyWise',
      debugShowCheckedModeBanner: false,

      // Light theme — uses accent color
      theme: AppTheme.lightTheme(primary: accent),

      // Dark / AMOLED theme — AMOLED gets the pitch-black surface treatment
      darkTheme: settings.isAmoled
          ? AppTheme.amoledTheme(primary: accent)
          : AppTheme.darkTheme(primary: accent),

      // System / Light / Dark driven by settings
      themeMode: settings.flutterThemeMode,

      routerConfig: goRouter,
    );
  }
}
