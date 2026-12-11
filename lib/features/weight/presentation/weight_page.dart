import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:kalo_app/core/constants/app_strings.dart';
import 'package:kalo_app/core/providers/profile_provider.dart';
import 'package:kalo_app/features/weight/data/weight_repository.dart';
import 'package:kalo_app/features/weight/domain/bmi.dart';
import 'package:kalo_app/features/weight/presentation/widgets/weight_line_chart.dart';

class WeightPage extends ConsumerStatefulWidget {
  const WeightPage({super.key});

  @override
  ConsumerState<WeightPage> createState() => _WeightPageState();
}

class _WeightPageState extends ConsumerState<WeightPage> {
  // Days to look back; null = all
  int? _rangeDays = 30;

  static const _filters = <(String, int?)>[
    (AppStrings.filter7D, 7),
    (AppStrings.filter30D, 30),
    (AppStrings.filter90D, 90),
    (AppStrings.filterAll, null),
  ];

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> all) {
    if (_rangeDays == null) return all;
    final cutoff = DateTime.now().subtract(Duration(days: _rangeDays!));
    final cutoffStr =
        '${cutoff.year.toString().padLeft(4, '0')}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';
    return all
        .where((l) => l['log_date'].toString().compareTo(cutoffStr) >= 0)
        .toList();
  }

  Color _bmiColor(BmiCategory c) {
    switch (c) {
      case BmiCategory.underweight:
        return Colors.blue;
      case BmiCategory.normal:
        return Colors.green;
      case BmiCategory.overweight:
        return Colors.orange;
      case BmiCategory.obese:
        return Colors.red;
    }
  }

  Future<void> _showLogSheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _LogWeightSheet(),
    );
    if (saved == true) {
      ref.invalidate(weightLogsProvider);
      ref.invalidate(profileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.weightLogged)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(weightLogsProvider);
    final profile = ref.watch(profileProvider).value;
    final heightCm = (profile?['height'] as num?)?.toDouble();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.weightTracker,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${AppStrings.error}$e')),
        data: (all) {
          final visible = _filtered(all);
          final latest = all.isEmpty ? null : all.last;
          final currentWeight = latest == null
              ? (profile?['current_weight'] as num?)?.toDouble()
              : (latest['weight_kg'] as num).toDouble();

          double? totalChange;
          if (all.length > 1) {
            totalChange = (all.last['weight_kg'] as num).toDouble() -
                (all.first['weight_kg'] as num).toDouble();
          }
          double? periodChange;
          if (visible.length > 1) {
            periodChange = (visible.last['weight_kg'] as num).toDouble() -
                (visible.first['weight_kg'] as num).toDouble();
          }

          BmiResult? bmi;
          if (currentWeight != null && heightCm != null && heightCm > 0) {
            bmi = calculateBmi(currentWeight, heightCm);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      AppStrings.currentWeight,
                      currentWeight == null
                          ? '-'
                          : '${currentWeight.toStringAsFixed(1)} kg',
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _summaryCard(
                      AppStrings.totalChange,
                      totalChange == null ? '-' : _signed(totalChange),
                    ),
                  ),
                ],
              ),
              const Gap(12),
              _bmiCard(bmi),
              const Gap(24),
              Row(
                children: [
                  for (final f in _filters) ...[
                    ChoiceChip(
                      label: Text(f.$1),
                      selected: _rangeDays == f.$2,
                      onSelected: (_) => setState(() => _rangeDays = f.$2),
                    ),
                    const Gap(8),
                  ],
                ],
              ),
              const Gap(8),
              if (periodChange != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text(
                      '${_signed(periodChange)} ${AppStrings.weightThisPeriod}',
                    ),
                    backgroundColor: Colors.grey[100],
                    side: BorderSide.none,
                  ),
                ),
              const Gap(8),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    AppStrings.noWeightLogs,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              else
                WeightLineChart(logs: visible),
              const Gap(24),
              if (all.isNotEmpty) ...[
                const Text(
                  AppStrings.weightHistory,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const Gap(8),
                for (final log in all.reversed) _historyTile(log),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showLogSheet,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.logWeight),
      ),
    );
  }

  String _signed(double v) =>
      '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} kg';

  Widget _summaryCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const Gap(4),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _bmiCard(BmiResult? bmi) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: bmi == null
          ? Text(
              AppStrings.setHeightForBmi,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            )
          : Row(
              children: [
                const Text(
                  AppStrings.bmi,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Gap(12),
                Text(
                  bmi.bmi.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _bmiColor(bmi.category).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bmi.label,
                    style: TextStyle(
                      color: _bmiColor(bmi.category),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _historyTile(Map<String, dynamic> log) {
    final notes = log['notes'] as String?;
    return Dismissible(
      key: ValueKey('w_${log['id']}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) async {
        await ref
            .read(weightRepositoryProvider)
            .deleteLog((log['id'] as num).toInt());
        ref.invalidate(weightLogsProvider);
        ref.invalidate(profileProvider);
      },
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          '${(log['weight_kg'] as num).toStringAsFixed(1)} kg',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          notes == null ? log['log_date'].toString() : '${log['log_date']} • $notes',
        ),
      ),
    );
  }
}

class _LogWeightSheet extends ConsumerStatefulWidget {
  const _LogWeightSheet();

  @override
  ConsumerState<_LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends ConsumerState<_LogWeightSheet> {
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final w = ref.read(profileProvider).value?['current_weight'];
    if (w != null) _weightController.text = w.toString();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final w = double.tryParse(_weightController.text.trim().replaceAll(',', '.'));
    if (w == null || w < 20 || w > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.enterValidWeight)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(weightRepositoryProvider).logWeight(
            weightKg: w,
            date: _date,
            notes: _notesController.text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppStrings.failed}$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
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
              AppStrings.logWeight,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Gap(16),
            TextField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: AppStrings.weightKg,
                border: OutlineInputBorder(),
              ),
            ),
            const Gap(12),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: AppStrings.date,
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(dateText),
              ),
            ),
            const Gap(12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: AppStrings.notesOptional,
                hintText: AppStrings.notesHint,
                border: OutlineInputBorder(),
              ),
            ),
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
