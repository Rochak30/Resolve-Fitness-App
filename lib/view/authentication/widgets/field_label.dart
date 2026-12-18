import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/auth_colors.dart';

/// Small muted label above a field, with an optional hint on the right.
class FieldLabel extends StatelessWidget {
  final String label;
  final String? trailing;
  final Color trailingColor;

  const FieldLabel(
    this.label, {
    super.key,
    this.trailing,
    this.trailingColor = AuthColors.onSurfaceVariant,
  });

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AuthColors.onSurfaceVariant,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        if (trailing != null)
          Text(
            trailing!,
            style: style.copyWith(color: trailingColor, fontSize: 12),
          ),
      ],
    );
  }
}
