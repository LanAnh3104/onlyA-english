// ignore_for_file: prefer_const_constructors, use_super_parameters, no_leading_underscores_for_local_identifiers, avoid_init_to_null, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../themes/theme.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData prefixIcon;
  final bool suffixIcon_Password;
  final bool obscureText;
  final RxBool? isPasswordVisible;
  final Function()? toggleVisibility;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    required this.suffixIcon_Password,
    this.obscureText = false,
    this.isPasswordVisible,
    this.toggleVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.outfit(
          color: AppTheme.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: labelText,
          hintStyle: GoogleFonts.outfit(
            color: AppTheme.textSecondary.withOpacity(0.6),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            prefixIcon, 
            color: AppTheme.textSecondary,
            size: 22,
          ),
          suffixIcon: suffixIcon_Password && isPasswordVisible != null
              ? Obx(() {
                  return IconButton(
                    icon: Icon(
                      isPasswordVisible!.value
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: AppTheme.textSecondary,
                      size: 20,
                    ),
                    onPressed: toggleVisibility,
                  );
                })
              : null,
          filled: true,
          fillColor: Colors.white.withOpacity(0.5),
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.error, width: 1),
          ),
        ),
      ),
    );
  }
}
