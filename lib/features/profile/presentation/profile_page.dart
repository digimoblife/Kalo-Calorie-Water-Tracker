import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/providers/notification_settings_provider.dart';
import 'package:kalo_app/core/router/route_names.dart';
import 'package:kalo_app/features/auth/data/auth_repository.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _manualCalController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _manualCalController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final data = await Supabase.instance.client
        .from('profiles')
        .select('current_weight, height, daily_calorie_target')
        .eq('id', user.id)
        .single();

    setState(() {
      _weightController.text = data['current_weight'].toString();
      _heightController.text = data['height'].toString();
      _manualCalController.text = data['daily_calorie_target'].toString();
      _isLoading = false;
    });
  }

  Future<void> _updateProfile() async {
    setState(() => _isSaving = true);
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final newTarget = int.parse(_manualCalController.text);

      await Supabase.instance.client
          .from('profiles')
          .update({
            'current_weight': double.parse(_weightController.text),
            'height': double.parse(_heightController.text),
            'daily_calorie_target': newTarget,
          })
          .eq('id', user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.profileUpdated)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("${AppStrings.error}$e")));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final notifSettings = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.black,
                    child: Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                  const Gap(16),
                  Text(
                    user?.email ?? "User",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const Gap(32),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppStrings.physicalData,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Gap(16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: AppStrings.weight,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const Gap(16),
                      Expanded(
                        child: TextFormField(
                          controller: _heightController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: AppStrings.height,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Gap(24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppStrings.calorieTarget,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Gap(8),
                  TextFormField(
                    controller: _manualCalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: AppStrings.dailyTarget,
                      border: OutlineInputBorder(),
                      helperText: AppStrings.adjustTargetHint,
                    ),
                  ),

                  const Gap(40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(AppStrings.saveChanges),
                    ),
                  ),

                  const Gap(24),
                  const Divider(),
                  const Gap(16),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.monitor_weight_outlined),
                    title: const Text(
                      AppStrings.weightTracker,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(AppStrings.weightProgressSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.weight),
                  ),
                  const Divider(),
                  const Gap(16),

                  // Notification Settings Section
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, size: 22),
                      const Gap(8),
                      const Text(
                        AppStrings.notifications,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: notifSettings.enabled,
                        activeThumbColor: Colors.black,
                        onChanged: (val) {
                          ref
                              .read(notificationSettingsProvider.notifier)
                              .toggleEnabled(val);
                        },
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppStrings.notificationsSubtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),

                  if (notifSettings.enabled) ...[
                    const Gap(16),
                    _buildTimeTile(
                      context: context,
                      title: AppStrings.breakfastReminder,
                      time: notifSettings.breakfastTime,
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: notifSettings.breakfastTime,
                        );
                        if (picked != null) {
                          ref
                              .read(notificationSettingsProvider.notifier)
                              .setBreakfastTime(picked);
                        }
                      },
                    ),
                    _buildTimeTile(
                      context: context,
                      title: AppStrings.lunchReminder,
                      time: notifSettings.lunchTime,
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: notifSettings.lunchTime,
                        );
                        if (picked != null) {
                          ref
                              .read(notificationSettingsProvider.notifier)
                              .setLunchTime(picked);
                        }
                      },
                    ),
                    _buildTimeTile(
                      context: context,
                      title: AppStrings.dinnerReminder,
                      time: notifSettings.dinnerTime,
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: notifSettings.dinnerTime,
                        );
                        if (picked != null) {
                          ref
                              .read(notificationSettingsProvider.notifier)
                              .setDinnerTime(picked);
                        }
                      },
                    ),
                    const Gap(8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        AppStrings.streakSaverReminder,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: const Text(
                        AppStrings.streakSaverSubtitle,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      value: notifSettings.streakSaverEnabled,
                      activeThumbColor: Colors.black,
                      onChanged: (val) {
                        ref
                            .read(notificationSettingsProvider.notifier)
                            .toggleStreakSaver(val);
                      },
                    ),
                  ],

                  const Gap(24),
                  const Divider(),
                  const Gap(24),

                  TextButton.icon(
                    onPressed: () async {
                      final router = GoRouter.of(context);
                      await ref.read(authRepositoryProvider).logout();
                      router.go(AppRoutes.login);
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text(
                      AppStrings.signOut,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTimeTile({
    required BuildContext context,
    required String title,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    final formatted =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Text(
          formatted,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
      onTap: onTap,
    );
  }
}
