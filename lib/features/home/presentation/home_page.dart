import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/router/route_names.dart';
import 'package:kalo_app/features/home/data/home_repository.dart';
import 'package:kalo_app/features/logging/data/food_repository.dart';
import 'package:kalo_app/core/services/streak_service.dart';
import 'package:kalo_app/features/home/presentation/widgets/streak_milestone_dialog.dart';
import 'package:kalo_app/features/home/presentation/widgets/weekly_insights_card.dart';
import 'package:kalo_app/features/home/presentation/widgets/water_progress_ring.dart';
import 'package:kalo_app/features/home/presentation/widgets/macro_progress_rings.dart';
import 'package:kalo_app/features/home/presentation/widgets/net_calories_stats.dart';
import 'package:kalo_app/features/exercise/data/exercise_repository.dart';
import 'package:kalo_app/features/exercise/presentation/log_exercise_sheet.dart';
import 'package:kalo_app/features/home/presentation/widgets/notification_permission_sheet.dart';
import 'package:kalo_app/core/providers/notification_settings_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _milestoneChecked = false;

  @override
  void initState() {
    super.initState();
    // Reading the provider restores saved reminder schedules on app start.
    ref.read(notificationSettingsProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeShowNotificationPermissionSheet(context, ref);
    });
  }

  Widget _buildWeightTile(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.weight),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.monitor_weight_outlined, size: 22),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.weightProgress,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const Gap(2),
                  Text(
                    AppStrings.weightProgressSubtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseSection(List exerciseLogs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              AppStrings.exercises,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            TextButton.icon(
              onPressed: () async {
                final saved = await showLogExerciseSheet(context);
                if (saved && mounted) {
                  ref.invalidate(dashboardDataProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(AppStrings.exerciseLogged)),
                  );
                }
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text(AppStrings.logExercise),
            ),
          ],
        ),
        if (exerciseLogs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              AppStrings.noExerciseToday,
              style: TextStyle(color: Colors.grey[600]),
            ),
          )
        else
          for (final log in exerciseLogs)
            Dismissible(
              key: ValueKey('ex_${log['id']}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (_) async {
                await ref
                    .read(exerciseRepositoryProvider)
                    .deleteLog(log['id'] as int);
                ref.invalidate(dashboardDataProvider);
              },
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department_outlined),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log['exercise_name'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "${log['duration_minutes']} min",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      "-${log['calories_burned']} ${AppStrings.kcal}",
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardDataProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.history_edu),
          tooltip: AppStrings.historyTooltip,
          onPressed: () {
            context.push(AppRoutes.history);
          },
        ),

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appTitle,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              AppStrings.dashboard,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),

        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 20,
                ),
                const Gap(4),
                dashboardAsync.when(
                  data: (data) => Text(
                    "${data['profile']['current_streak']} ${AppStrings.day}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  error: (_, __) => const Text("-"),
                  loading: () => const SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const CircleAvatar(
              radius: 14,
              backgroundColor: Colors.black,
              child: Icon(Icons.person, size: 16, color: Colors.white),
            ),
            tooltip: AppStrings.myProfile,
            onPressed: () async {
              await context.push(AppRoutes.profile);
              ref.invalidate(dashboardDataProvider);
            },
          ),
        ],
      ),

      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('${AppStrings.error}$err')),
        data: (data) {
          final int target = data['profile']['daily_calorie_target'] ?? 2000;
          final int consumed = data['totalConsumed'];
          final int burned = data['total_burned'] ?? 0;
          final int net = consumed - burned;
          final int remainingCalories = target - consumed + burned;
          final List exerciseLogs = data['exercise_logs'] ?? [];
          final double progress = (net / target).clamp(0.0, 1.0);

          final int proteinTarget = data['profile']['protein_target_gram'] ?? 150;
          final int carbsTarget = data['profile']['carbs_target_gram'] ?? 200;
          final int fatsTarget = data['profile']['fats_target_gram'] ?? 67;
          final int totalProtein = data['totalProtein'] ?? 0;
          final int totalCarbs = data['totalCarbs'] ?? 0;
          final int totalFats = data['totalFats'] ?? 0;

          final int currentStreak = data['profile']['current_streak'] ?? 0;
          if (!_milestoneChecked) {
            _milestoneChecked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              final milestone = await StreakService.checkMilestone(currentStreak);
              if (milestone != null && context.mounted) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => StreakMilestoneDialog(
                    milestone: milestone,
                    onDismiss: () async {
                      Navigator.pop(context);
                      await StreakService.markCelebrated(milestone);
                    },
                  ),
                );
              }
            });
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(dashboardDataProvider),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: CircularProgressIndicator(
                          value: 1,
                          strokeWidth: 15,
                          color: Colors.grey[200],
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 15,
                          color: Colors.black,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "$net",
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              height: 1,
                            ),
                          ),
                          Text(
                            "${AppStrings.of} $target ${AppStrings.kcal}",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Gap(4),
                  const Text(
                    AppStrings.netCalories,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),

                  const Gap(16),

                  NetCaloriesStats(
                    intake: consumed,
                    burned: burned,
                    remaining: remainingCalories,
                  ),

                  const Gap(32),

                  MacroProgressRings(
                    proteinCurrent: totalProtein,
                    proteinTarget: proteinTarget,
                    carbsCurrent: totalCarbs,
                    carbsTarget: carbsTarget,
                    fatsCurrent: totalFats,
                    fatsTarget: fatsTarget,
                  ),

                  const Gap(24),

                  WaterProgressRing(),

                  const Gap(24),

                  _buildWeightTile(context),

                  const Gap(24),

                  _buildExerciseSection(exerciseLogs),

                  const Gap(24),

                  WeeklyInsightsCard(),

                  const Gap(24),

                  // Monthly Recap Banner
                  InkWell(
                    onTap: () {
                      context.push(AppRoutes.recap);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6B9E6B).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6B9E6B).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              color: Color(0xFF6B9E6B),
                              size: 22,
                            ),
                          ),
                          const Gap(14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.monthlyRecap,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                                const Gap(2),
                                Text(
                                  AppStrings.recapSubtitle,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Gap(24),

                  if ((data['logs'] as List).isEmpty) ...[
                    Column(
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const Gap(16),
                        const Text(AppStrings.noFoodToday),
                        Text(
                          AppStrings.startTracking,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          AppStrings.foodLog,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          "${(data['logs'] as List).length} ${AppStrings.items}",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const Gap(16),

                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: (data['logs'] as List).length,
                      separatorBuilder: (_, __) => const Gap(12),
                      itemBuilder: (context, index) {
                        final log = (data['logs'] as List)[index];
                        final food = log['foods'];

                        return Dismissible(
                          key: ValueKey(log['id']),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) async {
                            await ref
                                .read(foodRepositoryProvider)
                                .deleteLog(log['id']);
                            ref.invalidate(dashboardDataProvider);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    _getMealIcon(log['meal_type']),
                                    color: Colors.black,
                                    size: 20,
                                  ),
                                ),
                                const Gap(16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        food['name'] ?? 'Unknown',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        "${log['meal_type']} • ${log['portion']}x ${AppStrings.portion}",
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Text(
                                  "${log['total_calories']} ${AppStrings.kcal}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const Gap(80),
                  ],
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push(AppRoutes.addFood);
          ref.invalidate(dashboardDataProvider);
        },
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.logFood),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

IconData _getMealIcon(String type) {
  switch (type) {
    case 'Breakfast':
      return Icons.wb_sunny_outlined;
    case 'Lunch':
      return Icons.restaurant;
    case 'Dinner':
      return Icons.nights_stay_outlined;
    case 'Snack':
      return Icons.coffee;
    default:
      return Icons.fastfood;
  }
}

