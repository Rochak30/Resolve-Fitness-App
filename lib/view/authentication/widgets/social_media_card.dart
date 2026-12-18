import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/auth_colors.dart';

class SocialMediaCard extends StatelessWidget {
  final String imagePath;
  final String label;

  const SocialMediaCard({
    super.key,
    required this.imagePath,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Card(
        // ---------- Look: soft filled surface, no border ----------
        color: AuthColors.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ---------- Logo ----------
            Image.asset(imagePath, width: 22, height: 22),
            const SizedBox(width: 10),

            // ---------- Label ----------
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AuthColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
