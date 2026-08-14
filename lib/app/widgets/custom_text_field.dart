// ============================================================================
// custom_text_field.dart — a reusable, pre-styled form input.
//
// WHY A CUSTOM WIDGET: LoginView and SignupView together need 5 text
// fields (email, password, name, password, email) that must all look
// identical. Without this widget, every field's rounded border + icon +
// padding would be copy-pasted 5 times — one visual tweak would then mean
// editing 5 places. Instead, every screen just does
// `CustomTextField(controller: ..., label: ..., icon: ..., validator: ...)`
// and styling changes happen once, here.
//
// USED BY: LoginView, SignupView (app/views/auth/).
// ============================================================================
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class CustomTextField extends StatelessWidget {
  /// Owns the field's current text. Created and disposed by the parent
  /// View (see LoginView/SignupView's State classes) — this widget never
  /// creates its own controller, so the parent always has direct access to
  /// the typed value (e.g. `_emailController.text.trim()` on submit).
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText; // true for password fields, to hide typed characters
  final TextInputType keyboardType;

  /// Runs when the parent Form validates (see Validators in app/utils/).
  /// Returning a String shows it as an error; returning null means "valid".
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
    );
  }
}
