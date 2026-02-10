import 'package:doctagan_medical/presentation/login_screen/otp_screen.dart';
import 'package:flutter/material.dart';
import '../presentation/medical_agenda/medical_agenda.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/treatment_journal/treatment_journal.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/doctor_chat/doctor_chat.dart';
import '../presentation/medications_management/medications_management.dart';
import '../presentation/user_profile/user_profile.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String medicalAgenda = '/medical-agenda';
  static const String splash = '/splash-screen';
  static const String homeDashboard = '/home-dashboard';
  static const String treatmentJournal = '/treatment-journal';
  static const String login = '/login-screen';
  static const String otp = '/otp-screen';
  static const String doctorChat = '/doctor-chat';
  static const String medicationsManagement = '/medications-management';
  static const String userProfile = '/user-profile';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    medicalAgenda: (context) => const MedicalAgenda(),
    splash: (context) => const SplashScreen(),
    homeDashboard: (context) => const HomeDashboard(),
    treatmentJournal: (context) => const TreatmentJournal(),
    login: (context) => const LoginScreen(),
    otp: (context) => const OtpScreen(),
    doctorChat: (context) => const DoctorChat(),
    medicationsManagement: (context) => const MedicationsManagement(),
    userProfile: (context) => const UserProfile(),
    // TODO: Add your other routes here
  };
  }




