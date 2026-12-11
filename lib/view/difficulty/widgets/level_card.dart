// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/difficulty_level.dart';

class LevelCard extends StatelessWidget {
  final DifficultyLevel level;
  final bool selected;
  final VoidCallback onTap;

  const LevelCard({
    super.key,
    required this.level,
    required this.selected,
    required this.onTap,
  });

  static const Color _primary = Color(0xFF006B5A);
  static const Color _text = Color(0xFF1F2D2B);
  static const Color _border = Color(0xFFD5DEDC);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _primary : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? _primary : _border),
        ),
        child: Text(
          level.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : _text,
          ),
        ),
      ),
    );
  }
}