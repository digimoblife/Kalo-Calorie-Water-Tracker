import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:kalo_app/core/constants/app_strings.dart';

final exerciseRepositoryProvider = Provider((ref) => ExerciseRepository());

class ExerciseRepository {
  final _supabase = Supabase.instance.client;

  Future<void> logExercise({
    required String name,
    required String category,
    required int durationMinutes,
    required int caloriesBurned,
    double? met,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception(AppStrings.notLoggedIn);

    await _supabase.from('exercise_logs').insert({
      'user_id': user.id,
      'exercise_name': name,
      'category': category,
      'duration_minutes': durationMinutes,
      'calories_burned': caloriesBurned,
      'met_value': ?met,
      'log_date': DateTime.now().toIso8601String().split('T')[0],
    });
  }

  Future<void> deleteLog(int id) async {
    await _supabase.from('exercise_logs').delete().eq('id', id);
  }
}
