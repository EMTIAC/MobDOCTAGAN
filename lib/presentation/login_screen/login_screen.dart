// lib/screens/login_screen.dart
import 'package:doctagan_medical/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/custom_icon_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhoneTogo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre numéro de téléphone';
    }
    final raw = value.trim();
    final cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final intlRegex = RegExp(r'^\+228\d{8}$'); // +228 followed by 8 digits
    final localRegex =
        RegExp(r'^[279]\d{7}$'); // starts with 2,7 or 9 and 8 digits total
    if (!(intlRegex.hasMatch(cleaned) || localRegex.hasMatch(cleaned))) {
      return 'Numéro togolais invalide. Exemple : +22890123456 ou 90123456';
    }
    return null;
  }

  Future<void> _sendOtpAndNavigate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final phoneRaw = _phoneController.text.trim();
    final phoneClean = phoneRaw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Simulate API call to send OTP
    await Future.delayed(const Duration(seconds: 2));

    // For demo: store the phone in route args; in real app you'd pass via provider or state manager
    if (mounted) {
      setState(() => _isLoading = false);
      // Navigator.pushNamed(context, '/otp-screen',
      //     arguments: {'phone': phoneClean});
      Navigator.pushNamed(context, AppRoutes.otp,
          arguments: {'phone': phoneClean});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 8.h),

                          // Logo block (kept from your design)
                          _buildLogo(),

                          SizedBox(height: 6.h),

                          // Welcome text (user chose phrase 3)
                          _buildWelcomeText(),

                          SizedBox(height: 4.h),

                          // Phone input
                          _buildPhoneField(),

                          SizedBox(height: 4.h),

                          // Continue button
                          _buildContinueButton(),

                          SizedBox(height: 3.h),

                          // Small helper / security indicator (kept lightweight)
                          _buildSecurityIndicator(),

                          const Spacer(),

                          // Footer small links (kept minimal)
                          _buildFooter(),

                          SizedBox(height: 3.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/images/DOCTAGAN.png',
            width: 25.w,
            height: 25.w,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 2.h),
          Text(
            'DOCTAGAN',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF213244),
              letterSpacing: 0.5,
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 0.5.h),
            height: 3,
            width: 15.w,
            decoration: BoxDecoration(
              color: const Color(0xFF53AD31),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      children: [
        Text(
          'Gérez vos soins et vos rendez-vous en toute simplicité.',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF213244),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 1.h),
        Text(
          'Entrez votre numéro de téléphone pour recevoir un code de vérification.',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7A8590),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Numéro de téléphone',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF213244),
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          enabled: !_isLoading,
          validator: _validatePhoneTogo,
          decoration: InputDecoration(
            hintText: '+228 90123456',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'phone',
                color: const Color(0xFF7A8590),
                size: 5.w,
              ),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2072B8), width: 2),
            ),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          ),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF213244),
          ),
        ),
      ],
    );
  }

  Widget _buildContinueButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _sendOtpAndNavigate,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2072B8),
        elevation: 0,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        minimumSize: Size(double.infinity, 7.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _isLoading
          ? SizedBox(
              width: 5.w,
              height: 5.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFFFFF)),
              ),
            )
          : Text(
              'Continuer',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
    );
  }

  Widget _buildSecurityIndicator() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF53AD31).withOpacity(0.14),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'verified_user',
            color: const Color(0xFF53AD31),
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connexion sécurisée',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF213244),
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Vos données médicales sont protégées.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF7A8590),
                    height: 1.33,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'En vous connectant, vous acceptez nos Conditions et notre Politique de confidentialité.',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7A8590),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
