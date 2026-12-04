import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class ExerciseFilterChips extends StatelessWidget {
  final Set<MuscleGroup> selectedMuscles;
  final Set<Equipment> selectedEquipment;
  final Set<ExerciseCategory> selectedCategories;
  final ValueChanged<MuscleGroup> onToggleMuscle;
  final ValueChanged<Equipment> onToggleEquipment;
  final ValueChanged<ExerciseCategory> onToggleCategory;

  const ExerciseFilterChips({
    super.key,
    required this.selectedMuscles,
    required this.selectedEquipment,
    required this.selectedCategories,
    required this.onToggleMuscle,
    required this.onToggleEquipment,
    required this.onToggleCategory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FilterChipRow<MuscleGroup>(
          label: 'Muscle group',
          values: MuscleGroup.values,
          selectedValues: selectedMuscles,
          labelOf: (m) => m.label,
          onToggle: onToggleMuscle,
        ),
        const SizedBox(height: 10),
        _FilterChipRow<Equipment>(
          label: 'Equipment',
          values: Equipment.values,
          selectedValues: selectedEquipment,
          labelOf: (e) => e.label,
          onToggle: onToggleEquipment,
        ),
        const SizedBox(height: 10),
        _FilterChipRow<ExerciseCategory>(
          label: 'Category',
          values: ExerciseCategory.values,
          selectedValues: selectedCategories,
          labelOf: (c) => c.label,
          onToggle: onToggleCategory,
        ),
      ],
    );
  }
}

class _FilterChipRow<T> extends StatelessWidget {
  final String label;
  final List<T> values;
  final Set<T> selectedValues;
  final String Function(T) labelOf;
  final ValueChanged<T> onToggle;

  const _FilterChipRow({
    required this.label,
    required this.values,
    required this.selectedValues,
    required this.labelOf,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            style: AppTextStyles.labelSm.copyWith(color: ProfileColors.mid),
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (int i = 0; i < values.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _buildChip(values[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(T value) {
    final isSelected = selectedValues.contains(value);

    return FilterChip(
      label: Text(
        labelOf(value),
        style: AppTextStyles.labelMd.copyWith(
          color: isSelected ? ProfileColors.dark : ProfileColors.mid,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onToggle(value),
      backgroundColor: Colors.white,
      selectedColor: ProfileColors.accent,
      checkmarkColor: ProfileColors.dark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      side: BorderSide(
        color: isSelected ? ProfileColors.accent : ProfileColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}
