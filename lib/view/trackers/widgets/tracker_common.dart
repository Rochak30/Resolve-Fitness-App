import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

const Color trackerBorder = Color(0xFFDDE3E8);

class TrackerSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;

  const TrackerSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = Colors.white,
    this.borderColor = trackerBorder,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final shadow = <BoxShadow>[
      BoxShadow(
        color: ProfileColors.dark.withValues(alpha: 0.06),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ];
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor),
    );

    if (onTap == null) {
      return Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor),
          boxShadow: shadow,
        ),
        child: Padding(padding: padding, child: child),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow,
      ),
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class TrackerSectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;

  const TrackerSectionTitle({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTextStyles.labelSm.copyWith(
            color: ProfileColors.mid,
            fontSize: 11,
            letterSpacing: 1.1,
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: AppTextStyles.bodySm.copyWith(
              color: ProfileColors.mid,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class TrackerBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final bool outlined;

  const TrackerBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: outlined
            ? Border.all(color: foreground.withValues(alpha: 0.28))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm.copyWith(
                fontSize: 10.5,
                letterSpacing: 0.3,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrackerMiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;
  final double valueSize;

  const TrackerMiniStat({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = ProfileColors.dark,
    this.labelColor = ProfileColors.mid,
    this.valueSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: AppTextStyles.headlineSm.copyWith(
              fontSize: valueSize,
              fontWeight: FontWeight.w800,
              color: valueColor,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 9.5,
              letterSpacing: 0.6,
              color: labelColor,
            ),
          ),
        ),
      ],
    );
  }
}

class TrackerCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final double size;

  const TrackerCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background = Colors.white,
    this.foreground = ProfileColors.dark,
    this.borderColor,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: CircleBorder(
          side: BorderSide(color: borderColor ?? trackerBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: size * 0.48,
              color: enabled
                  ? foreground
                  : foreground.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class TrackerButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final bool compact;

  const TrackerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.background = AppColors.green,
    this.foreground = Colors.white,
    this.borderColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = enabled ? background : background.withValues(alpha: 0.45);
    final fg = enabled ? foreground : foreground.withValues(alpha: 0.6);
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        side: BorderSide(color: borderColor ?? Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: double.infinity,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: compact ? 40 : 50),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 16,
                vertical: compact ? 8 : 12,
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: compact ? 16 : 18, color: fg),
                      SizedBox(width: compact ? 5 : 8),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: (compact
                                  ? AppTextStyles.labelMd
                                  : AppTextStyles.labelLg)
                              .copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                            fontSize: compact ? 12 : 14.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TrackerFormCue extends StatelessWidget {
  final String cue;
  final Color tint;
  final Color iconColor;
  final String title;

  const TrackerFormCue({
    super.key,
    required this.cue,
    required this.tint,
    required this.iconColor,
    this.title = 'Form cue',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.tips_and_updates_outlined,
                size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: AppTextStyles.labelSm.copyWith(
                    color: iconColor,
                    letterSpacing: 0.9,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  cue,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.dark,
                    height: 1.4,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TrackerProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color backgroundColor;
  final double height;

  const TrackerProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.backgroundColor = const Color(0xFFE4EAEE),
    this.height = 9,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: backgroundColor,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      ),
    );
  }
}

class TrackerErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const TrackerErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return TrackerSurface(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFFDECEC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFFB3261E),
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Could not load your reps',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLg.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 160,
            child: TrackerButton(
              label: 'Try again',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}
