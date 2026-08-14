// ============================================================================
// custom_button.dart — a reusable primary action button with a built-in
// loading state.
//
// WHY: every submit action in this app (login, signup, logout) needs the
// exact same behavior — full-width, rounded, and it should show a spinner
// AND become unclickable while a request is in flight (so the user can't
// double-tap and fire two signups). Building that once here means every
// screen just passes `isLoading: controller.isLoading.value` and gets that
// behavior for free.
//
// USED BY: LoginView, SignupView, ProfileTabView.
// ============================================================================
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        // onPressed: null disables a Flutter button entirely (greys it
        // out and ignores taps) — that's how we prevent double submits
        // while isLoading is true.
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2.5),
              )
            : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
