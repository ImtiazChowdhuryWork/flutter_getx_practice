// ============================================================================
// login_view.dart — the "V" in MVC: pure UI for the Login screen.
//
// A View's job is ONLY to display things and forward user actions to its
// Controller — notice this file never imports AuthService or Dio. It:
//   - owns the TextEditingControllers + the Form's GlobalKey (form-local UI
//     state that has no reason to live in AuthController)
//   - runs Validators (app/utils/validators.dart) via the Form
//   - on submit, hands the typed values to AuthController.login() and lets
//     the controller decide what happens next (navigate / show an error)
//   - wraps the submit button in Obx() so it reacts to
//     AuthController.isLoading without any manual setState()
// ============================================================================
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Grabs the AuthController instance that app_pages.dart's binding
  // already Get.put() for the /login route — we don't create a new one here.
  final AuthController _controller = Get.find<AuthController>();

  @override
  void dispose() {
    // TextEditingControllers hold native resources and must be disposed
    // manually — Flutter won't do this for us automatically.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    // Runs every field's validator (see Validators.email/password). Only
    // calls the controller if every field returned null (valid).
    if (_formKey.currentState!.validate()) {
      _controller.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // Lets the form scroll up out of the way when the on-screen
            // keyboard opens, instead of overflowing off-screen.
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  const Icon(Icons.lock_outline, size: 64, color: AppColors.primary),
                  const SizedBox(height: 16),
                  const Text(
                    'Welcome back',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Log in to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: AppColors.textLight),
                  ),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 24),
                  // Obx rebuilds ONLY this button whenever
                  // _controller.isLoading changes — the rest of the screen
                  // (text, other fields) never rebuilds unnecessarily.
                  Obx(
                    () => CustomButton(
                      text: 'Log In',
                      isLoading: _controller.isLoading.value,
                      onPressed: _submit,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?", style: TextStyle(color: AppColors.textLight)),
                      TextButton(
                        // Pushes the /signup route on top of /login (rather
                        // than replacing it), so the phone's back button
                        // naturally returns here.
                        onPressed: () => Get.toNamed(AppRoutes.signup),
                        child: const Text('Sign up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
