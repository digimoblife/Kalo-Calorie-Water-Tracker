import 'package:flutter_test/flutter_test.dart';
import 'package:kalo_app/features/exercise/domain/exercise_presets.dart';
import 'package:kalo_app/features/weight/domain/bmi.dart';

void main() {
  group('calculateCaloriesBurned', () {
    test('MET * kg * hours', () {
      // 8.5 MET * 70 kg * 0.5 h = 297.5 -> 298
      expect(
        calculateCaloriesBurned(met: 8.5, userWeightKg: 70, durationMinutes: 30),
        298,
      );
    });
    test('zero duration burns nothing', () {
      expect(
        calculateCaloriesBurned(met: 8, userWeightKg: 70, durationMinutes: 0),
        0,
      );
    });
  });

  group('calculateBmi', () {
    test('70 kg / 175 cm is Normal', () {
      final r = calculateBmi(70, 175);
      expect(r.bmi, closeTo(22.86, 0.01));
      expect(r.category, BmiCategory.normal);
    });
    test('category boundaries', () {
      expect(calculateBmi(50, 180).category, BmiCategory.underweight);
      expect(calculateBmi(85, 175).category, BmiCategory.overweight);
      expect(calculateBmi(110, 175).category, BmiCategory.obese);
    });
  });
}
