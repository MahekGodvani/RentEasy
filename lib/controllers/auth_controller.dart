import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../admin/admin_dashboard.dart';
import '../../admin/admin_login.dart';
import '../../core/validators/app_validators.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final hidePassword = true.obs;
  final rememberMe = false.obs;
  final isLoading = false.obs;
  final isSettingUpAdmin = false.obs;

  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  Future<void> login() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await AuthRepository.instance.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAll(() => const AdminDashboard());
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Login Failed',
        _mapAuthError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Login Failed',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset() async {
    final emailError = AppValidators.validateEmail(emailController.text);
    if (emailError != null) {
      Get.snackbar(
        'Enter Email',
        'Please enter a valid admin email address first.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    try {
      await AuthRepository.instance.sendPasswordResetEmail(
        emailController.text,
      );
      Get.snackbar(
        'Reset Link Sent',
        'Password reset email sent to ${emailController.text.trim()}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Reset Failed',
        _mapAuthError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<void> logout() async {
    await AuthRepository.instance.signOut();
    Get.offAll(() => const AdminLoginPage());
  }

  Future<void> setupAndLoginAdmin() async {
    if (isSettingUpAdmin.value || isLoading.value) return;

    final typedEmail = emailController.text.trim();
    final typedPassword = passwordController.text;

    final useTyped =
        AppValidators.validateEmail(typedEmail) == null &&
        typedPassword.length >= 6;

    const envEmail = String.fromEnvironment('DEFAULT_ADMIN_EMAIL');
    const envPassword = String.fromEnvironment('DEFAULT_ADMIN_PASSWORD');

    final email = useTyped ? typedEmail : envEmail;
    final password = useTyped ? typedPassword : envPassword;

    if (email.isEmpty || password.length < 6) {
      Get.snackbar(
        'Credentials Required',
        'Enter an admin email & password (6+ chars), or run with --dart-define-from-file=.env.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    emailController.text = email;
    passwordController.text = password;

    isSettingUpAdmin.value = true;
    try {
      await AuthRepository.instance.setupAdminAccount(
        email: email,
        password: password,
      );
      Get.snackbar(
        'Admin Ready',
        'Admin account ($email) synced to Firebase.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
      Get.offAll(() => const AdminDashboard());
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Setup Failed',
        _mapAuthError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Setup Failed',
        'Could not set up admin account: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSettingUpAdmin.value = false;
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'admin-only':
        return e.message ?? 'Admin account required.';
      default:
        return e.message ?? 'Authentication error (${e.code}).';
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
