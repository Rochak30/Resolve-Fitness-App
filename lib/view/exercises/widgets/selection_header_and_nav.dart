import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

/// Top brand bar displaying the RESOLVE TRAIN mark, notification bell, and avatar.
class SelectionTopBar extends StatelessWidget {
  final VoidCallback onNotificationsTap;
  final VoidCallback onAvatarTap;
  final bool showNotifications;
  final String? avatarInitials;

  const SelectionTopBar({
    super.key,
    required this.onNotificationsTap,
    required this.onAvatarTap,
    this.showNotifications = true,
    this.avatarInitials,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedInitials = avatarInitials?.trim();
    final hasInitials = trimmedInitials != null && trimmedInitials.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE3E8EC)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const _ResolveBrandBadge(),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'RESOLVE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 1.0,
                        color: const Color(0xFF3A8F83),
                      ),
                    ),
                    Text(
                      'TRAIN',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSm.copyWith(
                        fontSize: 16,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                        color: ProfileColors.dark,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (showNotifications) ...[
                InkWell(
                  onTap: onNotificationsTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          size: 24,
                          color: ProfileColors.mid,
                        ),
                        Positioned(
                          top: 1,
                          right: 2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: ProfileColors.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ProfileColors.border, width: 1.5),
                    color: hasInitials ? const Color(0xFFB5DDD7) : AppColors.mint,
                  ),
                  child: hasInitials
                      ? Text(
                          trimmedInitials.toUpperCase(),
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: ProfileColors.dark,
                          ),
                        )
                      : ClipOval(
                          child: Image.asset(
                            'assets/images/gym.jpeg',
                            fit: BoxFit.cover,
                            alignment: const Alignment(0.1, -0.5),
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.person_outline_rounded,
                              size: 18,
                              color: ProfileColors.dark,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResolveBrandBadge extends StatelessWidget {
  const _ResolveBrandBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFF141B1F),
        borderRadius: BorderRadius.circular(9),
      ),
      child: CustomPaint(
        painter: _MountainMarkPainter(),
      ),
    );
  }
}

class _MountainMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final backPeak = Path()
      ..moveTo(w * 0.16, h * 0.72)
      ..lineTo(w * 0.42, h * 0.30)
      ..lineTo(w * 0.62, h * 0.56)
      ..lineTo(w * 0.72, h * 0.42)
      ..lineTo(w * 0.86, h * 0.72)
      ..close();

    canvas.drawPath(
      backPeak,
      Paint()..color = const Color(0xFF4CA89B),
    );

    final frontPeak = Path()
      ..moveTo(w * 0.24, h * 0.72)
      ..lineTo(w * 0.52, h * 0.36)
      ..lineTo(w * 0.78, h * 0.72)
      ..close();

    canvas.drawPath(
      frontPeak,
      Paint()..color = ProfileColors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Secondary header row with back button, program title, and trailing actions.
class SelectionContextBar extends StatelessWidget {
  final String programSubtitle;
  final String programTitle;
  final VoidCallback onBack;
  final VoidCallback? onCalendarTap;
  final VoidCallback? onMenuTap;
  final Widget? trailing;

  const SelectionContextBar({
    super.key,
    required this.programSubtitle,
    required this.programTitle,
    required this.onBack,
    this.onCalendarTap,
    this.onMenuTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SelectionCircleButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onTap: onBack,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  programSubtitle.toUpperCase(),
                  maxLines: 1,
                  style: AppTextStyles.labelSm.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0.9,
                    color: const Color(0xFF3A8F83),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  programTitle.toUpperCase(),
                  maxLines: 1,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: ProfileColors.dark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (trailing != null)
          trailing!
        else ...[
          SelectionCircleButton(
            icon: Icons.calendar_today_outlined,
            iconSize: 17,
            tooltip: 'Schedule',
            onTap: onCalendarTap ?? () {},
          ),
          const SizedBox(width: 8),
          SelectionCircleButton(
            icon: Icons.more_vert_rounded,
            tooltip: 'More options',
            onTap: onMenuTap ?? () {},
          ),
        ],
      ],
    );
  }
}

class SelectionCircleButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final Color? iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const SelectionCircleButton({
    super.key,
    required this.icon,
    this.iconSize = 19,
    this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(
        side: BorderSide(color: Color(0xFFDDE3E8)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              size: iconSize,
              color: iconColor ?? ProfileColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}
