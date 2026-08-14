// ============================================================================
// validators.dart — reusable form-field validation functions.
//
// USED BY: the `validator:` parameter of CustomTextField in LoginView and
// SignupView (app/views/auth/). Flutter's Form widget calls these
// automatically when `_formKey.currentState!.validate()` runs (see the
// _submit() methods in those views) — if any validator returns a non-null
// string, that string is shown as an error under the field and the form is
// considered invalid (submission is blocked before any API call is made).
//
// NOTE: this is CLIENT-SIDE validation only, for instant UX feedback. The
// Go API (controllers/auth_controller.go) validates again on its side —
// client-side checks can always be bypassed, so the server never trusts
// them alone.
// ============================================================================
class Validators {
  Validators._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    return null; // null = "this field is valid"
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\-\.]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      // Matches the minimum length the Go API also enforces
      // (see controllers/auth_controller.go's Signup validation).
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}
