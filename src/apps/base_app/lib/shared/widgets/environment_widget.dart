import 'package:flutter/material.dart';
import 'package:core_configuration/core_configuration.dart';
import 'package:core_design_system/core_design_system.dart' hide Icon;
import 'package:core_localization/core_localization.dart';

/// Widget to display current environment configuration
class EnvironmentBanner extends StatelessWidget {
  const EnvironmentBanner({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final EnvironmentConfig config = EnvironmentConfig.current;

    // Only show banner in non-production environments
    if (config.flavor.isProduction) {
      return child;
    }

    return Banner(
      message: config.flavor.name.toUpperCase(),
      location: BannerLocation.topEnd,
      color: _getBannerColor(config.flavor),
      child: child,
    );
  }

  Color _getBannerColor(AppFlavor flavor) {
    switch (flavor) {
      case AppFlavor.dev:
        return Colors.green;
      case AppFlavor.staging:
        return Colors.orange;
      case AppFlavor.production:
        return Colors.red;
    }
  }
}

/// Widget to display environment information
class EnvironmentInfoWidget extends StatelessWidget {
  const EnvironmentInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final EnvironmentConfig config = EnvironmentConfig.current;

    return Card(
      margin: const EdgeInsets.all(AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.settings, size: AppSpacing.iconMd),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppLocalizations.of(context).environmentConfiguration,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            _buildInfoRow(AppLocalizations.of(context).flavor,
                config.flavor.name.toUpperCase()),
            _buildInfoRow(
                AppLocalizations.of(context).appNameLabel, config.appName),
            _buildInfoRow(
                AppLocalizations.of(context).apiUrl, config.apiBaseUrl),
            _buildInfoRow(AppLocalizations.of(context).apiTimeout,
                '${config.apiTimeout}s'),
            _buildInfoRow(
                AppLocalizations.of(context).logging,
                config.enableLogging
                    ? AppLocalizations.of(context).enabled
                    : AppLocalizations.of(context).disabled),
            _buildInfoRow(
                AppLocalizations.of(context).analytics,
                config.enableAnalytics
                    ? AppLocalizations.of(context).enabled
                    : AppLocalizations.of(context).disabled),
            _buildInfoRow(
                AppLocalizations.of(context).crashlytics,
                config.enableCrashlytics
                    ? AppLocalizations.of(context).enabled
                    : AppLocalizations.of(context).disabled),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
