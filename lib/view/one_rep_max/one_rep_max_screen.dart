// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/view/one_rep_max/widgets/one_rep_max_result_card.dart';
import 'package:resolve/view/one_rep_max/widgets/saved_lift_card.dart';
import 'package:resolve/view/one_rep_max/widgets/working_weights_card.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';
import 'package:resolve/viewmodel/one_rep_max_viewmodel.dart';

// Estimates a one-rep max from a set the user has done, and shows the
// weights to train with.
class OneRepMaxScreen extends StatefulWidget {
  const OneRepMaxScreen({super.key});

  @override
  State<OneRepMaxScreen> createState() => _OneRepMaxScreenState();
}

class _OneRepMaxScreenState extends State<OneRepMaxScreen> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _repsController = TextEditingController();

  // ---------- Load the saved lifts ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OneRepMaxViewModel>().load();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  // ---------- Actions ----------
  void _estimate() {
    FocusScope.of(context).unfocus();
    context.read<OneRepMaxViewModel>().estimate(
      _weightController.text,
      _repsController.text,
    );
  }

  void _showRecord(OneRepMaxRecord record) {
    _weightController.text = formatKg(record.kg);
    _repsController.text = '${record.reps}';
    context.read<OneRepMaxViewModel>().showRecord(record);
  }

  Future<void> _save() async {
    final bool saved = await context.read<OneRepMaxViewModel>().save();
    if (!mounted) return;
    _showMessage(saved ? 'Saved to your lifts' : 'Could not save the lift.');
  }

  Future<void> _delete(OneRepMaxRecord record) async {
    final bool deleted = await context.read<OneRepMaxViewModel>().delete(
      record.lift,
    );
    if (!mounted) return;
    _showMessage(
      deleted ? '${record.lift.label} removed' : 'Could not remove the lift.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final OneRepMaxViewModel viewModel = context.watch<OneRepMaxViewModel>();
    final OneRepMaxRecord? result = viewModel.result;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'One-rep max',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- The set ----------
            const Text(
              'Estimate your max',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Enter a hard set you did with good form.',
              style: TextStyle(color: AppColors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            _buildLiftChips(viewModel),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildField(
                    controller: _weightController,
                    label: 'Weight (kg)',
                    decimal: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    controller: _repsController,
                    label: 'Reps',
                    decimal: false,
                  ),
                ),
              ],
            ),
            if (viewModel.inputError != null) ...[
              const SizedBox(height: 8),
              Text(
                viewModel.inputError!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _estimate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Estimate',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),

            // ---------- The result ----------
            if (result != null) ...[
              const SizedBox(height: 16),
              OneRepMaxResultCard(
                record: result,
                isSaved: viewModel.isResultSaved,
                onSave: viewModel.isSaving ? null : _save,
              ),
              const SizedBox(height: 12),
              WorkingWeightsCard(oneRepMax: result.oneRepMax),
              const SizedBox(height: 8),
              const Text(
                'Worked out with the Epley formula. It is an estimate, so warm '
                'up well and use a spotter for heavy sets.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            ],

            // ---------- Saved lifts ----------
            const SizedBox(height: 24),
            const Text(
              'My saved lifts',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ..._buildSavedLifts(viewModel),
          ],
        ),
      ),
    );
  }

  // ---------- Lift ----------
  Widget _buildLiftChips(OneRepMaxViewModel viewModel) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final Lift lift in Lift.values)
          ChoiceChip(
            label: Text(lift.label),
            selected: lift == viewModel.lift,
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: AppColors.green,
            side: BorderSide(
              color: lift == viewModel.lift
                  ? AppColors.green
                  : AppColors.border,
            ),
            labelStyle: TextStyle(
              color: lift == viewModel.lift ? Colors.white : AppColors.textDark,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            onSelected: (_) => viewModel.selectLift(lift),
          ),
      ],
    );
  }

  // ---------- One number box ----------
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required bool decimal,
  }) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(decimal ? r'[0-9.,]' : r'[0-9]'),
        ),
      ],
      onChanged: (_) => context.read<OneRepMaxViewModel>().clearResult(),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
      ),
    );
  }

  List<Widget> _buildSavedLifts(OneRepMaxViewModel viewModel) {
    if (viewModel.isLoading) {
      return const [
        Center(child: CircularProgressIndicator(color: AppColors.green)),
      ];
    }

    if (viewModel.errorMessage != null) {
      return [
        Text(viewModel.errorMessage!),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: viewModel.load,
            child: const Text('Try again'),
          ),
        ),
      ];
    }

    if (viewModel.records.isEmpty) {
      return const [
        Text(
          'Nothing saved yet. Estimate a lift and save it to see it here.',
          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),
      ];
    }

    return [
      for (final OneRepMaxRecord record in viewModel.records)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SavedLiftCard(
            record: record,
            onTap: () => _showRecord(record),
            onDelete: () => _delete(record),
          ),
        ),
    ];
  }
}
