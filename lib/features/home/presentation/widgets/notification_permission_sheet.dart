import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/providers/notification_settings_provider.dart';

const String _keyPromptShown = 'notif_prompt_shown';

/// Shows the gentle "Stay on Track" permission sheet once per install.
Future<void> maybeShowNotificationPermissionSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_keyPromptShown) ?? false) return;
  if (!context.mounted) return;

  // Mark as shown up-front so a dismissed sheet never nags again.
  await prefs.setBool(_keyPromptShown, true);
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.stayOnTrack,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Gap(8),
          Text(
            AppStrings.stayOnTrackDesc,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          const Gap(24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                Navigator.pop(sheetContext);
                ref
                    .read(notificationSettingsProvider.notifier)
                    .toggleEnabled(true);
              },
              child: const Text(AppStrings.enableReminders),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                ref
                    .read(notificationSettingsProvider.notifier)
                    .toggleEnabled(false);
              },
              child: const Text(AppStrings.notNow),
            ),
          ),
        ],
      ),
    ),
  );
}
