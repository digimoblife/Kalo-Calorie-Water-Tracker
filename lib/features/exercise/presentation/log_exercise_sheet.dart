import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/providers/profile_provider.dart';
import 'package:kalo_app/features/exercise/data/exercise_repository.dart';
import 'package:kalo_app/features/exercise/domain/exercise_presets.dart';

IconData _iconFor(String name) {
  switch (name) {
    case 'directions_walk':
      return Icons.directions_walk;
    case 'directions_run':
      return Icons.directions_run;
    case 'flash_on':
      return Icons.flash_on;
    case 'directions_bike':
      return Icons.directions_bike;
    case 'fitness_center':
      return Icons.fitness_center;
    case 'pool':
      return Icons.pool;
    case 'timer':
      return Icons.timer;
    case 'self_improvement':
      return Icons.self_improvement;
    case 'sports_tennis':
      return Icons.sports_tennis;
    case 'sports_soccer':
      return Icons.sports_soccer;
    default:
      return Icons.directions_run;
  }
}

/// Opens the "Log Exercise" sheet. Returns true if an exercise was saved.
Future<bool> showLogExerciseSheet(BuildContext context) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _LogExerciseSheet(),
  );
  return saved ?? false;
}

class _LogExerciseSheet extends ConsumerStatefulWidget {
  const _LogExerciseSheet();

  @override
  ConsumerState<_LogExerciseSheet> createState() => _LogExerciseSheetState();
}

class _LogExerciseSheetState extends ConsumerState<_LogExerciseSheet> {
  ExercisePreset? _selected = kExercisePresets.first;
  bool get _isCustom => _selected == null;

  final _durationController = TextEditingController(text: '30');
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _durationController.dispose();
    _nameController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  int? get _duration {
    final v = int.tryParse(_durationController.text.trim());
    return (v != null && v > 0 && v <= 1440) ? v : null;
  }

  double get _weightKg {
    final w = ref.read(profileProvider).value?['current_weight'];
    return (w as num?)?.toDouble() ?? 70.0;
  }

  int? get _estimate {
    final d = _duration;
    if (d == null || _selected == null) return null;
    return calculateCaloriesBurned(
      met: _selected!.met,
      userWeightKg: _weightKg,
      durationMinutes: d,
    );
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    final duration = _duration;
    if (duration == null) return _toast(AppStrings.enterValidDuration);

    String name;
    String category;
    int calories;
    double? met;

    if (_isCustom) {
      calories = int.tryParse(_caloriesController.text.trim()) ?? 0;
      if (calories <= 0) return _toast(AppStrings.enterValidCalories);
      name = _nameController.text.trim().isEmpty
          ? AppStrings.customExercise
          : _nameController.text.trim();
      category = 'Other';
    } else {
      calories = _estimate!;
      name = _selected!.name;
      category = _selected!.category;
      met = _selected!.met;
    }

    setState(() => _saving = true);
    try {
      await ref.read(exerciseRepositoryProvider).logExercise(
            name: name,
            category: category,
            durationMinutes: duration,
            caloriesBurned: calories,
            met: met,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        _toast('${AppStrings.failed}$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch so the (auto-dispose) profile stays loaded for the weight lookup.
    ref.watch(profileProvider);
    final estimate = _estimate;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.logExercise,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Gap(16),
            const Text(
              AppStrings.selectExercise,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const Gap(8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in kExercisePresets)
                  ChoiceChip(
                    avatar: Icon(_iconFor(p.iconName), size: 16),
                    label: Text(p.name),
                    selected: _selected == p,
                    onSelected: (_) => setState(() => _selected = p),
                  ),
                ChoiceChip(
                  avatar: const Icon(Icons.edit, size: 16),
                  label: const Text(AppStrings.customExercise),
                  selected: _isCustom,
                  onSelected: (_) => setState(() => _selected = null),
                ),
              ],
            ),
            const Gap(16),
            if (_isCustom) ...[
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: AppStrings.exerciseName,
                  border: OutlineInputBorder(),
                ),
              ),
              const Gap(12),
            ],
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: AppStrings.durationMinutes,
                border: OutlineInputBorder(),
              ),
            ),
            if (_isCustom) ...[
              const Gap(12),
              TextField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: AppStrings.caloriesBurnedInput,
                  border: OutlineInputBorder(),
                ),
              ),
            ] else ...[
              const Gap(12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(AppStrings.estBurn),
                    Text(
                      estimate == null ? '-' : '$estimate ${AppStrings.kcal}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Gap(20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(AppStrings.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
