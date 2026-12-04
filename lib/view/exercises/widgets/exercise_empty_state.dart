import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class ExerciseEmptyState extends StatelessWidget {
  final bool showAllEquipment;
  final int hiddenByEquipmentCount;
  final VoidCallback onClearFilters;
  final VoidCallback onShowAllEquipment;

  const ExerciseEmptyState({
    super.key,
    required this.showAllEquipment,
    required this.hiddenByEquipmentCount,
    required this.onClearFilters,
    required this.onShowAllEquipment,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 56,
              color: ProfileColors.mid,
            ),
            const SizedBox(height: 14),
            Text(
              'No results found',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSm.copyWith(
                color: ProfileColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No exercises match your current search or filters.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: Text(
                    'Clear filters',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.dark,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ProfileColors.dark,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: ProfileColors.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                if (!showAllEquipment && hiddenByEquipmentCount > 0)
                  ElevatedButton.icon(
                    onPressed: onShowAllEquipment,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: Text(
                      'Show all equipment',
                      style: AppTextStyles.labelMd.copyWith(
                        color: ProfileColors.dark,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ProfileColors.accent,
                      foregroundColor: ProfileColors.dark,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Try a different muscle group or a shorter name',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
            ),
          ],
        ),
      ),
    );
  }
}
