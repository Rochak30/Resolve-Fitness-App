// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// A number with its name underneath, such as 5.24 over "Distance (km)".
class RunStat extends StatelessWidget {
  final String value;
  final String label;

  const RunStat({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
      ],
    );
  }
}
