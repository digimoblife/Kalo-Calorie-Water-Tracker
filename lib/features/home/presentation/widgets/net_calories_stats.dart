import 'package:flutter/material.dart';
import 'package:kalo_app/core/constants/app_strings.dart';

/// Micro stats bar under the hero ring: Food Intake / Exercise Burned / Remaining.
class NetCaloriesStats extends StatelessWidget {
  final int intake;
  final int burned;
  final int remaining;

  const NetCaloriesStats({
    super.key,
    required this.intake,
    required this.burned,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _stat(AppStrings.foodIntake, intake == 0 ? '0' : '+$intake'),
          _divider(),
          _stat(AppStrings.exerciseBurned, burned == 0 ? '0' : '-$burned'),
          _divider(),
          _stat(AppStrings.remaining, '$remaining'),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 28, color: Colors.grey[300]);

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value ${AppStrings.kcal}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
