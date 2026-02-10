import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Navigation item configuration for bottom bar
enum BottomNavItem { home, search, profile }

/// Custom bottom navigation bar for DOCTAGAN medical application
/// Implements bottom-heavy thumb zone strategy for one-handed medical task management
/// Provides quick access to core medical functions with haptic feedback
class CustomBottomBar extends StatelessWidget {
  /// Current selected navigation item
  final BottomNavItem currentItem;

  /// Callback when navigation item is tapped
  final ValueChanged<BottomNavItem>? onItemTapped;

  /// Whether to show notification badges on items
  final bool showBadges;

  /// Notification count for specific items (optional)
  final Map<BottomNavItem, int>? badgeCounts;

  const CustomBottomBar({
    super.key,
    required this.currentItem,
    this.onItemTapped,
    this.showBadges = false,
    this.badgeCounts,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: const Color(0x0F213244), // Subtle shadow for elevation
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72, // Optimized for thumb reach with adequate touch targets
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context: context,
                item: BottomNavItem.home,
                icon: Icons.home_rounded,
                label: 'Home',
                route: '/home-dashboard',
              ),
              _buildNavItem(
                context: context,
                item: BottomNavItem.search,
                icon: Icons.search_rounded,
                label: 'Search',
                route: '/home-dashboard', // Search functionality within home
              ),
              _buildNavItem(
                context: context,
                item: BottomNavItem.profile,
                icon: Icons.person_rounded,
                label: 'Profile',
                route: '/home-dashboard', // Profile access from home
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds individual navigation item with medical-optimized touch targets
  Widget _buildNavItem({
    required BuildContext context,
    required BottomNavItem item,
    required IconData icon,
    required String label,
    required String route,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = currentItem == item;
    final badgeCount = badgeCounts?[item] ?? 0;
    final hasBadge = showBadges && badgeCount > 0;

    return Expanded(
      child: InkWell(
        onTap: () {
          if (onItemTapped != null) {
            onItemTapped!(item);
          } else {
            // Default navigation behavior
            if (!isSelected) {
              Navigator.pushReplacementNamed(context, route);
            }
          }
        },
        splashColor: colorScheme.primary.withValues(alpha: 0.12),
        highlightColor: colorScheme.primary.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with optional badge
              SizedBox(
                height: 32,
                width: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 28,
                      color: isSelected
                          ? colorScheme.primary
                          : theme.bottomNavigationBarTheme.unselectedItemColor,
                    ),
                    if (hasBadge)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFEF4444,
                            ), // Error color for alerts
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 2,
                            ),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Center(
                            child: Text(
                              badgeCount > 99 ? '99+' : badgeCount.toString(),
                              style: GoogleFonts.inter(
                                fontSize: 10,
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
              const SizedBox(height: 4),
              // Label
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: isSelected
                      ? colorScheme.primary
                      : theme.bottomNavigationBarTheme.unselectedItemColor,
                  letterSpacing: 0.4,
                  height: 1.33,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
