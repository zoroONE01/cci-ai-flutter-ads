import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:core_design_system/core_design_system.dart' hide Icon;
import 'package:base_app/shared/widgets/environment_widget.dart';

/// Home page of the application
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.baseApp),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            const Icon(
              Icons.home,
              size: AppSpacing.iconXl,
              color: Colors.blue,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.welcomeToBaseApp,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.baseAppDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Environment Info
            const EnvironmentInfoWidget(),

            const SizedBox(height: AppSpacing.lg),

            _buildInfoCard(
              icon: Icons.architecture,
              title: context.l10n.cleanArchitecture,
              description: context.l10n.cleanArchitectureDescription,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildInfoCard(
              icon: Icons.layers,
              title: context.l10n.modularStructure,
              description: context.l10n.modularStructureDescription,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildInfoCard(
              icon: Icons.check_circle,
              title: context.l10n.bestPractices,
              description: context.l10n.bestPracticesDescription,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppSpacing.iconLg,
              color: Colors.blue,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
