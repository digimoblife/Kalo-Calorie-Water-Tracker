import 'package:kalo_app/core/constants/app_strings.dart';

enum BmiCategory { underweight, normal, overweight, obese }

class BmiResult {
  final double bmi;
  final BmiCategory category;
  final String label;

  const BmiResult({
    required this.bmi,
    required this.category,
    required this.label,
  });
}

BmiResult calculateBmi(double weightKg, double heightCm) {
  final heightM = heightCm / 100.0;
  final bmi = weightKg / (heightM * heightM);

  if (bmi < 18.5) {
    return BmiResult(
      bmi: bmi,
      category: BmiCategory.underweight,
      label: AppStrings.underweight,
    );
  } else if (bmi < 25.0) {
    return BmiResult(
      bmi: bmi,
      category: BmiCategory.normal,
      label: AppStrings.normalWeight,
    );
  } else if (bmi < 30.0) {
    return BmiResult(
      bmi: bmi,
      category: BmiCategory.overweight,
      label: AppStrings.overweight,
    );
  }
  return BmiResult(
    bmi: bmi,
    category: BmiCategory.obese,
    label: AppStrings.obese,
  );
}
