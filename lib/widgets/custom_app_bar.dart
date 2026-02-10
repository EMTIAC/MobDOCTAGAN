import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App bar variant types for different medical contexts
enum AppBarVariant {
  standard, // Default app bar with back button
  home, // Home dashboard without back button
  search, // App bar with search functionality
  profile, // Profile screen with settings
}

/// Custom app bar for DOCTAGAN medical application
/// Implements clinical minimalism with clear hierarchy for medical workflows
/// Provides contextual actions and maintains medical professionalism
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Title text displayed in the app bar
  final String title;

  /// App bar variant determining layout and actions
  final AppBarVariant variant;

  /// Optional leading widget (overrides default back button)
  final Widget? leading;

  /// Optional trailing actions
  final List<Widget>? actions;

  /// Callback for search functionality
  final VoidCallback? onSearchTap;

  /// Callback for notification icon tap
  final VoidCallback? onNotificationTap;

  /// Whether to show notification badge
  final bool showNotificationBadge;

  /// Notification count for badge
  final int notificationCount;

  /// Whether the app bar should be transparent
  final bool transparent;

  const CustomAppBar({
    super.key,
    required this.title,
    this.variant = AppBarVariant.standard,
    this.leading,
    this.actions,
    this.onSearchTap,
    this.onNotificationTap,
    this.showNotificationBadge = false,
    this.notificationCount = 0,
    this.transparent = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      backgroundColor: transparent ? Colors.transparent : colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: transparent ? 0 : 0,
      centerTitle: false,
      leading: _buildLeading(context),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
          letterSpacing: 0.15,
          height: 1.27,
        ),
      ),
      actions: _buildActions(context),
    );
  }

  /// Builds leading widget based on variant
  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;

    switch (variant) {
      case AppBarVariant.home:
        // Home variant has no leading widget
        return null;
      case AppBarVariant.standard:
      case AppBarVariant.search:
      case AppBarVariant.profile:
        // Standard back button with medical-appropriate styling
        return IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
          splashRadius: 24,
        );
    }
  }

  /// Builds action widgets based on variant
  List<Widget>? _buildActions(BuildContext context) {
    if (actions != null) return actions;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final List<Widget> actionWidgets = [];

    switch (variant) {
      case AppBarVariant.home:
        // Home variant shows search and notifications
        actionWidgets.add(
          IconButton(
            icon: const Icon(Icons.search_rounded, size: 24),
            onPressed:
                onSearchTap ??
                () {
                  // Default search behavior - could open search screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Search medical information',
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
            tooltip: 'Search',
            splashRadius: 24,
          ),
        );
        actionWidgets.add(_buildNotificationButton(context, colorScheme));
        break;

      case AppBarVariant.search:
        // Search variant shows filter option
        actionWidgets.add(
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 24),
            onPressed: () {
              // Filter functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Filter medical records',
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Filter',
            splashRadius: 24,
          ),
        );
        break;

      case AppBarVariant.profile:
        // Profile variant shows settings
        actionWidgets.add(
          IconButton(
            icon: const Icon(Icons.settings_rounded, size: 24),
            onPressed: () {
              // Settings functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Medical settings',
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Settings',
            splashRadius: 24,
          ),
        );
        break;

      case AppBarVariant.standard:
        // Standard variant may show contextual actions
        break;
    }

    return actionWidgets.isEmpty ? null : actionWidgets;
  }

  /// Builds notification button with optional badge
  Widget _buildNotificationButton(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_rounded, size: 24),
          onPressed:
              onNotificationTap ??
              () {
                // Default notification behavior
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Medical notifications',
                      style: GoogleFonts.inter(fontSize: 14),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
          tooltip: 'Notifications',
          splashRadius: 24,
        ),
        if (showNotificationBadge && notificationCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444), // Error color for alerts
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.surface, width: 2),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Center(
                child: Text(
                  notificationCount > 99 ? '99+' : notificationCount.toString(),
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
    );
  }
}
