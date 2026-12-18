import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/auth_colors.dart';

/// Soft hero banner at the top of the register screen: the athlete photo
/// sits behind a gentle fade into the page background, with a quiet
/// wordmark block over it.
class RegisterHero extends StatelessWidget {
  static const double height = 240;

  final String imageUrl;

  const RegisterHero({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ---------- Background image ----------
          const ColoredBox(color: AuthColors.surfaceHigh),
          Transform.scale(
            scale: 1.05,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
              errorBuilder: (context, error, stackTrace) =>
                  const _HeroFallback(),
            ),
          ),

          // ---------- Fade to background (top -> bottom) ----------
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AuthColors.background.withValues(alpha: 0.25),
                  AuthColors.background.withValues(alpha: 0.55),
                  AuthColors.background,
                ],
              ),
            ),
          ),

          // ---------- Fade to background (bottom -> top) ----------
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AuthColors.background,
                  AuthColors.background.withValues(alpha: 0.75),
                  AuthColors.background.withValues(alpha: 0),
                ],
              ),
            ),
          ),

          // ---------- Foreground content ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _AltitudePill(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resolve',
                      style: TextStyle(
                        fontSize: 30,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: AuthColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Create your account',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AuthColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        'Start training — your plans, logs and progress, '
                        'all in one place.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AuthColors.onSurfaceVariant.withValues(
                            alpha: 0.9,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AltitudePill extends StatelessWidget {
  const _AltitudePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AuthColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Kathmandu · 1,400 m',
            style: TextStyle(
              fontSize: 11,
              height: 14 / 11,
              fontWeight: FontWeight.w500,
              color: AuthColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDCE5DF), Color(0xFFC9D6CD), Color(0xFFE4E9E5)],
        ),
      ),
    );
  }
}
