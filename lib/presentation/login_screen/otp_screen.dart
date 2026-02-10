// lib/screens/otp_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;

  late String phoneNumber;
  Timer? _timer;
  int _secondsRemaining = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _secondsRemaining = 30;
    _canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _canResend = true;
          _timer?.cancel();
        }
      });
    });
  }

  // Simulate verifying OTP with backend
  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      _showSnack('Veuillez entrer un code à 6 chiffres');
      return;
    }

    setState(() => _isVerifying = true);
    await Future.delayed(const Duration(seconds: 2)); // simulate network
    setState(() => _isVerifying = false);

    // For demo: accept any 6-digit code as valid
    Navigator.pushReplacementNamed(context, '/home-dashboard');
  }

  Future<void> _resendOtp() async {
    if (!_canResend) return;
    setState(() => _isResending = true);
    await Future.delayed(const Duration(seconds: 2)); // simulate sending
    setState(() => _isResending = false);
    _startCountdown();
    _showSnack('Code renvoyé sur votre numéro');
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get phone from arguments if provided
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args.containsKey('phone')) {
      phoneNumber = args['phone'] as String;
    } else {
      phoneNumber = '';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF213244),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: const Color(0xFF213244)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 4.h),
            Text(
              'Vérification du numéro',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF213244),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Entrez le code à 6 chiffres envoyé sur $phoneNumber',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF7A8590),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),

            // OTP input
            _buildOtpField(),

            SizedBox(height: 3.h),

            // Verify button
            ElevatedButton(
              onPressed: _isVerifying ? null : _verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2072B8),
                padding: EdgeInsets.symmetric(vertical: 2.h),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _isVerifying
                  ? SizedBox(
                      width: 5.w,
                      height: 5.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFFFFFFFF)),
                      ),
                    )
                  : Text(
                      'Valider',
                      style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
            ),

            SizedBox(height: 2.h),

            // Resend row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _canResend
                      ? 'Vous n\'avez pas reçu le code ?'
                      : 'Renvoyer le code dans',
                  style: GoogleFonts.inter(
                      fontSize: 13, color: const Color(0xFF7A8590)),
                ),
                SizedBox(width: 8),
                _canResend
                    ? TextButton(
                        onPressed: _isResending ? null : _resendOtp,
                        child: Text(
                          _isResending ? 'Envoi...' : 'Renvoyer',
                          style: GoogleFonts.inter(
                              fontSize: 13, color: const Color(0xFF2072B8)),
                        ),
                      )
                    : Text(
                        ' ${_secondsRemaining}s',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: const Color(0xFF213244)),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpField() {
    return Center(
      child: SizedBox(
        width: 80.w,
        child: TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            hintText: '•• •• ••',
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          ),
          style: GoogleFonts.inter(fontSize: 20, letterSpacing: 8),
        ),
      ),
    );
  }
}
