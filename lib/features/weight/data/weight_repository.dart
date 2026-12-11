import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:kalo_app/core/constants/app_strings.dart';

final weightRepositoryProvider = Provider((ref) => WeightRepository());

/// All weight logs for the current user, oldest first.
final weightLogsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.watch(weightRepositoryProvider).getLogs();
});

String _dateStr(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class WeightRepository {
  final _supabase = Supabase.instance.client;

  String get _userId {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception(AppStrings.notLoggedIn);
    return user.id;
  }

  Future<List<Map<String, dynamic>>> getLogs() async {
    final data = await _supabase
        .from('weight_logs')
        .select()
        .eq('user_id', _userId)
        .order('log_date', ascending: true);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Inserts or overwrites the entry for [date] (one entry per day).
  Future<void> logWeight({
    required double weightKg,
    required DateTime date,
    String? notes,
  }) async {
    await _supabase.from('weight_logs').upsert({
      'user_id': _userId,
      'weight_kg': weightKg,
      'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      'log_date': _dateStr(date),
    }, onConflict: 'user_id,log_date');
    await _syncProfileWeight();
  }

  Future<void> deleteLog(int id) async {
    await _supabase.from('weight_logs').delete().eq('id', id);
    await _syncProfileWeight();
  }

  /// Keeps profiles.current_weight equal to the most recent log.
  Future<void> _syncProfileWeight() async {
    final latest = await _supabase
        .from('weight_logs')
        .select('weight_kg')
        .eq('user_id', _userId)
        .order('log_date', ascending: false)
        .limit(1)
        .maybeSingle();
    if (latest != null) {
      await _supabase
          .from('profiles')
          .update({'current_weight': latest['weight_kg']}).eq('id', _userId);
    }
  }
}
