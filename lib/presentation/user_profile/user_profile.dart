import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_image_widget.dart';
import './widgets/emergency_contact_card.dart';
import './widgets/profile_section_widget.dart';
import 'widgets/emergency_contact_card.dart';
import 'widgets/profile_section_widget.dart';

/// User Profile Screen
/// Comprehensive patient information management with medical data organization
class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  // Mock user data
  final Map<String, dynamic> _userData = {
    'name': 'Marie Dupont',
    'phone': '+33 6 12 34 56 78',
    'email': 'marie.dupont@email.fr',
    'bloodType': 'O+',
    'allergies': ['Pénicilline', 'Arachides'],
    'conditions': ['Asthme', 'Hypertension'],
    'insurance': {
      'provider': 'Sécurité Sociale',
      'policyNumber': '1 85 06 75 123 456 78',
      'coverage': 'Régime général',
    },
    'emergencyContacts': [
      {
        'name': 'Jean Dupont',
        'relationship': 'Époux',
        'phone': '+33 6 98 76 54 32',
      },
      {
        'name': 'Dr. Martin',
        'relationship': 'Médecin traitant',
        'phone': '+33 1 23 45 67 89',
      },
    ],
  };

  bool _notificationsEnabled = true;
  bool _biometricEnabled = true;

  void _handleEditPersonalInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Édition des informations personnelles',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF2072B8),
      ),
    );
  }

  void _handleEditMedicalInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Édition des informations médicales',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF2072B8),
      ),
    );
  }

  void _handleEditInsurance() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Édition de l\'assurance',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF2072B8),
      ),
    );
  }

  void _handleEmergencyCall(String phone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appel vers $phone',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF53AD31),
      ),
    );
  }

  void _handleExportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Exporter les données',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF213244),
          ),
        ),
        content: Text(
          'Générer un rapport PDF de vos informations médicales?',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7A8590),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.inter(color: const Color(0xFF7A8590)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Rapport PDF généré avec succès',
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  backgroundColor: const Color(0xFF53AD31),
                ),
              );
            },
            child: Text(
              'Exporter',
              style: GoogleFonts.inter(color: const Color(0xFF2072B8)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // Profile header with photo
          SliverAppBar(
            expandedHeight: 25.h,
            pinned: true,
            backgroundColor: const Color(0xFF2072B8),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2072B8), Color(0xFF1A5A8F)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 6.h),
                    // Profile photo
                    Container(
                      width: 25.w,
                      height: 25.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: CustomImageWidget(
                          imageUrl:
                              'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg',
                          semanticLabel:
                              'Professional woman with brown hair in white medical setting',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _userData['name'],
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 0.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_user,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            'Profil vérifié',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  // Settings menu
                },
                icon: const Icon(Icons.settings),
                color: Colors.white,
              ),
            ],
          ),

          // Profile content
          SliverToBoxAdapter(
            child: Column(
              children: [
                SizedBox(height: 2.h),

                // Personal Information
                ProfileSectionWidget(
                  title: 'Informations personnelles',
                  icon: Icons.person_outline,
                  onEdit: _handleEditPersonalInfo,
                  fields: [
                    ProfileFieldWidget(
                      label: 'Nom complet',
                      value: _userData['name'],
                    ),
                    ProfileFieldWidget(
                      label: 'Téléphone',
                      value: _userData['phone'],
                    ),
                    ProfileFieldWidget(
                      label: 'Email',
                      value: _userData['email'],
                    ),
                  ],
                ),

                // Medical Information
                ProfileSectionWidget(
                  title: 'Informations médicales',
                  icon: Icons.medical_information_outlined,
                  onEdit: _handleEditMedicalInfo,
                  fields: [
                    ProfileFieldWidget(
                      label: 'Groupe sanguin',
                      value: _userData['bloodType'],
                    ),
                    ProfileFieldWidget(
                      label: 'Allergies',
                      value: (_userData['allergies'] as List).join(', '),
                      isHighlighted: true,
                    ),
                    ProfileFieldWidget(
                      label: 'Conditions chroniques',
                      value: (_userData['conditions'] as List).join(', '),
                    ),
                  ],
                ),

                // Insurance Information
                ProfileSectionWidget(
                  title: 'Assurance',
                  icon: Icons.shield_outlined,
                  onEdit: _handleEditInsurance,
                  fields: [
                    ProfileFieldWidget(
                      label: 'Assureur',
                      value: _userData['insurance']['provider'],
                    ),
                    ProfileFieldWidget(
                      label: 'Numéro de police',
                      value: _userData['insurance']['policyNumber'],
                    ),
                    ProfileFieldWidget(
                      label: 'Couverture',
                      value: _userData['insurance']['coverage'],
                    ),
                  ],
                ),

                // Emergency Contacts
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF213244).withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFEF4444,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.emergency_outlined,
                              color: const Color(0xFFEF4444),
                              size: 5.w,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Contacts d\'urgence',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF213244),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      ...(_userData['emergencyContacts'] as List).map((
                        contact,
                      ) {
                        return EmergencyContactCard(
                          name: contact['name'],
                          relationship: contact['relationship'],
                          phoneNumber: contact['phone'],
                          onCall: () => _handleEmergencyCall(contact['phone']),
                        );
                      }),
                    ],
                  ),
                ),

                // Preferences Section
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF213244).withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF2072B8,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.tune,
                              color: const Color(0xFF2072B8),
                              size: 5.w,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Préférences',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF213244),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      SwitchListTile(
                        title: Text(
                          'Notifications',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF213244),
                          ),
                        ),
                        subtitle: Text(
                          'Recevoir des rappels de médicaments',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF7A8590),
                          ),
                        ),
                        value: _notificationsEnabled,
                        onChanged: (value) {
                          setState(() => _notificationsEnabled = value);
                        },
                        activeColor: const Color(0xFF2072B8),
                      ),
                      SwitchListTile(
                        title: Text(
                          'Authentification biométrique',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF213244),
                          ),
                        ),
                        subtitle: Text(
                          'Utiliser Face ID ou Touch ID',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF7A8590),
                          ),
                        ),
                        value: _biometricEnabled,
                        onChanged: (value) {
                          setState(() => _biometricEnabled = value);
                        },
                        activeColor: const Color(0xFF2072B8),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 2.h),

                // Export data button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: OutlinedButton.icon(
                    onPressed: _handleExportData,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Exporter les données médicales'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2072B8),
                      side: const BorderSide(color: Color(0xFF2072B8)),
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      minimumSize: Size(double.infinity, 6.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 4.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
