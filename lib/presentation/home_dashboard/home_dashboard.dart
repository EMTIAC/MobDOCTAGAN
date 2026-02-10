import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/dashboard_header.dart';
import './widgets/emergency_contact_button.dart';
import './widgets/feature_navigation_card.dart';

/// Home Dashboard (patient version)
/// Clean, future-proof, API-ready
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  bool _isRefreshing = false;

  // Mock values (until API is connected)
  int _unreadMessages = 3;
  int _upcomingAppointments = 2;
  int _medicationReminders = 1;

  // Patient data — API-ready
  final String _patientPhone = '+228 90 12 34 56';
  final String _patientId = ''; // hidden until real ID exists

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: CustomAppBar(
        title: 'Tableau de bord',
        variant: AppBarVariant.home,
        showNotificationBadge: _medicationReminders > 0,
        notificationCount: _medicationReminders,
        onNotificationTap: () {
          _showNotificationDialog(context);
        },
        onSearchTap: () => _navigateToSearch(context),
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: colorScheme.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER → now uses phone instead of fake doctor name
              DashboardHeader(
                patientName: _patientPhone,
                patientId: _patientId, // ID only displayed if real
              ),

              SizedBox(height: 3.h),

              _buildQuickStats(context),
              SizedBox(height: 3.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fonctionnalités principales',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                        letterSpacing: 0.15,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    _buildNavigationGrid(context),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              EmergencyContactButton(
                onTap: () => _handleEmergencyContact(context),
              ),

              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentItem: BottomNavItem.home,
        showBadges: true,
        badgeCounts: {BottomNavItem.search: 0, BottomNavItem.profile: 0},
        onItemTapped: (item) => _handleBottomNavigation(context, item),
      ),
    );
  }

  // ------------------------------
  // QUICK STATS
  // ------------------------------
  Widget _buildQuickStats(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            'Rendez-vous',
            _upcomingAppointments.toString(),
            'calendar_today',
            colorScheme.primary,
          ),
          _divider(colorScheme),
          _buildStatItem(
            context,
            'Messages',
            _unreadMessages.toString(),
            'chat_bubble_outline',
            const Color(0xFF53AD31),
          ),
          _divider(colorScheme),
          _buildStatItem(
            context,
            'Rappels',
            _medicationReminders.toString(),
            'notifications_active',
            const Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _divider(ColorScheme scheme) {
    return Container(
      width: 1,
      height: 6.h,
      color: scheme.primary.withOpacity(0.2),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    String icon,
    Color color,
  ) {
    return Column(
      children: [
        CustomIconWidget(iconName: icon, color: color, size: 6.w),
        SizedBox(height: 1.h),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10.sp,
            color: const Color(0xFF7A8590),
          ),
        ),
      ],
    );
  }

  // ------------------------------
  // NAV GRID
  // ------------------------------
  Widget _buildNavigationGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4.w,
      crossAxisSpacing: 4.w,
      childAspectRatio: 1.0,
      children: [
        FeatureNavigationCard(
          title: 'Journal de traitements',
          iconName: 'assignment',
          iconColor: AppTheme.primaryLight,
          onTap: () => Navigator.pushNamed(context, '/treatment-journal'),
        ),
        FeatureNavigationCard(
          title: 'Agenda médical',
          iconName: 'event',
          iconColor: AppTheme.primaryLight,
          showBadge: true,
          badgeCount: _upcomingAppointments,
          onTap: () => Navigator.pushNamed(context, '/medical-agenda'),
        ),
        FeatureNavigationCard(
          title: 'Chat médecin',
          iconName: 'chat',
          iconColor: const Color(0xFF53AD31),
          showBadge: true,
          badgeCount: _unreadMessages,
          onTap: () => Navigator.pushNamed(context, '/doctor-chat'),
        ),
        FeatureNavigationCard(
          title: 'Médicaments',
          iconName: 'medication',
          iconColor: const Color(0xFFF59E0B),
          showBadge: true,
          badgeCount: _medicationReminders,
          onTap: () => Navigator.pushNamed(context, '/medications'),
        ),
      ],
    );
  }

  // ------------------------------
  // REFRESH
  // ------------------------------
  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isRefreshing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Données synchronisées'),
        backgroundColor: const Color(0xFF53AD31),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ------------------------------
  // BOTTOM NAV
  // ------------------------------
  void _handleBottomNavigation(BuildContext context, BottomNavItem item) {
    switch (item) {
      case BottomNavItem.home:
        break;
      case BottomNavItem.search:
        _navigateToSearch(context);
        break;
      case BottomNavItem.profile:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }

  // ------------------------------
  // NAVIGATION HELPERS
  // ------------------------------
  void _navigateToSearch(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recherche médicale (à venir)'),
      ),
    );
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Notifications médicales'),
        content: Text('Rappel : Aspirine 100mg à 14h00'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _handleEmergencyContact(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Contact d\'urgence'),
        content: Text('Voulez-vous appeler les urgences ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Appel d\'urgence initié'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Appeler'),
          ),
        ],
      ),
    );
  }
}
