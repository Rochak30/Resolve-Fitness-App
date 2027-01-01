// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/run_entry.dart';
import 'package:resolve/view/run_entry/run_theme.dart';

class RunEntryTile extends StatelessWidget {
  final RunEntry entry;

  const RunEntryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RunTheme.border),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [RunTheme.primary, RunTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              entry.isTreadmill ? Icons.speed : Icons.directions_run,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: RunTheme.soft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.type.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: RunTheme.primary,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.dateLabel} • ${entry.timeLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: RunTheme.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${entry.distanceKm.toStringAsFixed(1)} km • ${entry.durationLabel}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: RunTheme.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.paceLabel} • ~${entry.calories} kcal'
                      '${entry.isTreadmill ? ' • ${entry.incline.toStringAsFixed(1)}% incline' : ''}',
                  style: const TextStyle(fontSize: 12, color: RunTheme.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}