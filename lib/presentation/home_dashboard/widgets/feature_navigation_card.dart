import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Navigation card for medical features
/// Provides touch-optimized access to core healthcare functions
class FeatureNavigationCard extends StatelessWidget {
  final String title;
  final String iconName;
  final Color iconColor;
  final Color? backgroundColor;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool showBadge;

  const FeatureNavigationCard({
    super.key,
    required this.title,
    required this.iconName,
    required this.iconColor,
    this.backgroundColor,
    required this.onTap,
    this.badgeCount,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: colorScheme.primary.withValues(alpha: 0.12),
        highlightColor: colorScheme.primary.withValues(alpha: 0.08),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor ?? const Color(0xFFFBFCFD),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F213244),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Icon Container
                    Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: iconName,
                          color: iconColor,
                          size: 6.w,
                        ),
                      ),
                    ),
                    // Title
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        letterSpacing: 0.1,
                        height: 1.43,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Badge for notifications
              if (showBadge && badgeCount != null && badgeCount! > 0)
                Positioned(
                  top: 2.w,
                  right: 2.w,
                  child: Container(
                    padding: EdgeInsets.all(1.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: backgroundColor ?? const Color(0xFFFBFCFD),
                        width: 2,
                      ),
                    ),
                    constraints: BoxConstraints(minWidth: 5.w, minHeight: 5.w),
                    child: Center(
                      child: Text(
                        badgeCount! > 99 ? '99+' : badgeCount.toString(),
                        style: GoogleFonts.inter(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.0,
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
