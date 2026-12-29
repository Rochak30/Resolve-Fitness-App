import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

class RunPermissionGate extends StatelessWidget {
  final RunTrackerState state;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetryCheck;
  final VoidCallback onLogin;

  const RunPermissionGate({
    super.key,
    required this.state,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onRetryCheck,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String title;
    final String body;
    final String primaryLabel;
    final VoidCallback primaryAction;
    String? secondaryLabel;
    VoidCallback? secondaryAction;

    switch (state) {
      case RunTrackerState.notSignedIn:
        icon = Icons.lock_outline_rounded;
        title = 'Please log in';
        body =
            'Sign in to record runs, save your GPS route, and view per-kilometre splits.';
        primaryLabel = 'Log in';
        primaryAction = onLogin;
      case RunTrackerState.locationServicesOff:
        icon = Icons.location_off_rounded;
        title = 'Turn on Location Services';
        body =
            'Resolve uses your location while you record a run, to measure distance and draw your route. It is saved only to your account.';
        primaryLabel = 'Open settings';
        primaryAction = onOpenSettings;
        secondaryLabel = 'I turned it on';
        secondaryAction = onRetryCheck;
      case RunTrackerState.permissionDeniedForever:
        icon = Icons.settings_outlined;
        title = 'Location permission needed';
        body =
            'Location access was permanently denied. Enable location permission in app settings so Resolve can record your run.';
        primaryLabel = 'Open settings';
        primaryAction = onOpenSettings;
        secondaryLabel = 'Check again';
        secondaryAction = onRetryCheck;
      case RunTrackerState.permissionDenied:
        icon = Icons.my_location_rounded;
        title = 'Location access required';
        body =
            'Resolve uses your location while you record a run, to measure distance and draw your route. It is saved only to your account.';
        primaryLabel = 'Allow';
        primaryAction = onAllow;
      case RunTrackerState.needsRationale:
      case RunTrackerState.idle:
      case RunTrackerState.ready:
      case RunTrackerState.tracking:
      case RunTrackerState.paused:
      case RunTrackerState.saving:
      case RunTrackerState.error:
        icon = Icons.directions_run_rounded;
        title = 'Allow location for run tracking';
        body =
            'Resolve uses your location while you record a run, to measure distance and draw your route. It is saved only to your account.';
        primaryLabel = 'Allow';
        primaryAction = onAllow;
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ProfileColors.border),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: ProfileColors.accent.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: ProfileColors.dark),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSm.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: ProfileColors.mid,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: primaryAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileColors.dark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    primaryLabel,
                    style: AppTextStyles.labelLg.copyWith(color: Colors.white),
                  ),
                ),
              ),
              if (secondaryLabel != null && secondaryAction != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: secondaryAction,
                  child: Text(
                    secondaryLabel,
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
