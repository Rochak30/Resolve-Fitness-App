import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class ExerciseSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const ExerciseSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          cursorColor: ProfileColors.dark,
          style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.dark),
          decoration: InputDecoration(
            hintText: 'Search exercises',
            hintStyle: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            prefixIcon: const Icon(
              Icons.search,
              color: ProfileColors.mid,
              size: 20,
            ),
            suffixIcon: value.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(
                      Icons.close,
                      color: ProfileColors.mid,
                      size: 20,
                    ),
                    onPressed: onClear,
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: ProfileColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: ProfileColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: ProfileColors.accent,
                width: 1.8,
              ),
            ),
          ),
        );
      },
    );
  }
}
