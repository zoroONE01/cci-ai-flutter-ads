import 'package:core_configuration/models/environment_config.dart';
import 'package:core_design_system/theme/app_theme.dart';
import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:base_app/shared/router/router_provider.dart';
import 'package:base_app/shared/widgets/environment_widget.dart';

/// Root application widget with Riverpod integration
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EnvironmentConfig config = EnvironmentConfig.current;
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: !config.flavor.isProduction,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: LocalizationDelegates.delegates,
      supportedLocales: SupportedLocale.supportedLocales,
      routerConfig: router,
      builder: (BuildContext context, Widget? child) {
        return EnvironmentBanner(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
