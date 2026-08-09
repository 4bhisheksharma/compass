import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../theme/app_colors.dart';

class PermissionRequestView extends StatelessWidget {
  const PermissionRequestView({
    super.key,
    required this.onPermissionChanged,
  });

  final VoidCallback onPermissionChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width * 0.08,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.goldAccent.withValues(alpha: 0.4),
                  width: 2,
                ),
                color: AppColors.dialInner,
              ),
              child: const Icon(
                Icons.explore_outlined,
                size: 52,
                color: AppColors.goldAccent,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Location Access Required',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'The compass needs location permission to read your device heading and show accurate direction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  await PermissionService.requestLocation();
                  onPermissionChanged();
                },
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('Enable Location'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.goldAccent,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await PermissionService.openSettings();
                onPermissionChanged();
              },
              child: const Text(
                'Open Settings',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
