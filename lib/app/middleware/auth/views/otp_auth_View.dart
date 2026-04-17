// ignore_for_file: file_names, use_key_in_widget_constructors, library_private_types_in_public_api, unnecessary_brace_in_string_interps

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../themes/snackbar.dart';
import '../../../themes/theme.dart';
import '../controllers/auth_controller.dart';

class OTPVerificationView extends StatefulWidget {
  @override
  _OTPVerificationViewState createState() => _OTPVerificationViewState();
}

class _OTPVerificationViewState extends State<OTPVerificationView> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  final int _otpLength = 6;

  int _remainingTime = 300; // Thời gian đếm ngược (giây)
  Timer? _timer;
  bool _isResendAvailable = false;
  late final String email;

  @override
  void initState() {
    super.initState();
    email = Get.arguments;
    _controllers = List.generate(_otpLength, (index) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (index) => FocusNode());
    _startTimer();
  }

  @override
  void dispose() {
    for (var controller in _controllers) controller.dispose();
    for (var node in _focusNodes) node.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingTime = 300;
      _isResendAvailable = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _timer?.cancel();
          _isResendAvailable = true;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Verification',
                    style: GoogleFonts.outfit(
                      fontSize: 36,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'We sent a code to $email.\nEnter it below to verify your account.',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 50),
                  
                  // OTP Input Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_otpLength, (index) {
                      return Container(
                        width: 45,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _focusNodes[index].hasFocus 
                                ? AppTheme.primary 
                                : Colors.white.withOpacity(0.05),
                            width: 2,
                          ),
                        ),
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            if (value.length == 1) {
                              if (index < _otpLength - 1) {
                                _focusNodes[index + 1].requestFocus();
                              } else {
                                _focusNodes[index].unfocus();
                              }
                            } else if (value.isEmpty) {
                              if (index > 0) {
                                _focusNodes[index - 1].requestFocus();
                              }
                            }
                            setState(() {});
                          },
                        ),
                      );
                    }),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Timer Section
                  Center(
                    child: Text(
                      'Resend code in ${_remainingTime ~/ 60}:${(_remainingTime % 60).toString().padLeft(2, '0')}',
                      style: GoogleFonts.outfit(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  if (_isResendAvailable)
                    Center(
                      child: TextButton(
                        onPressed: () {
                          _startTimer();
                          authController.reSendOTPEmail(email);
                          SnackBarCustom.GetSnackBarSuccess(title: 'Resent', content: 'OTP has been resent to your email.');
                        },
                        child: Text(
                          'Resend OTP Code',
                          style: GoogleFonts.outfit(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 40),
                  
                  // Verify Button
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: _isOTPValid()
                          ? LinearGradient(colors: [AppTheme.primary, AppTheme.accent])
                          : null,
                      color: _isOTPValid() ? null : Colors.white12,
                      boxShadow: _isOTPValid() ? [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ] : null,
                    ),
                    child: ElevatedButton(
                      onPressed: _isOTPValid()
                          ? () async {
                              String inputOTP = _controllers
                                  .map((controller) => controller.text)
                                  .join();

                              Get.dialog(
                                Center(child: CircularProgressIndicator(color: Colors.white)),
                                barrierDismissible: false,
                              );

                              bool success = await authController.verifyOTP(email, inputOTP);
                              Get.back();
                              
                              if (success) {
                                SnackBarCustom.GetSnackBarSuccess(
                                    title: 'Success',
                                    content: 'Account verified successfully!');
                                Get.offAllNamed('/login');
                              } else {
                                SnackBarCustom.GetSnackBarError(
                                    title: 'Invalid Code',
                                    content: 'Please check your OTP and try again.');
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text(
                        'VERIFY NOW',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _isOTPValid() ? Colors.white : Colors.white38,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isOTPValid() {
    return _controllers.every((controller) => controller.text.isNotEmpty);
  }
}

