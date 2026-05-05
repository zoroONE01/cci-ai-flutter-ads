import 'package:flutter/material.dart';
import 'package:core_design_system/core_design_system.dart' hide Icon;
import 'package:base_app/shared/constants/app_constants.dart';

/// Splash screen page
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flutter_dash,
              size: AppSpacing.iconXl * 2,
              color: Colors.blue,
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Initializing...',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            )
          ],
        ),
      ),
    );
  }
}
