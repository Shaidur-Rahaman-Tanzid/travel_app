import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_app/modules/auth/services/auth_service.dart';
import 'package:travel_app/modules/profile/services/user_service.dart';
import 'package:travel_app/modules/profile/controllers/profile_controller.dart';

class AuthController extends GetxController {
  // Observable variables
  final Rx<User?> user = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxBool isLoggedIn = false.obs;
  final RxBool isEmailVerified = false.obs;
  final RxBool showVerificationScreen = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to auth state changes
    ever(user, _handleAuthChanged);
    user.bindStream(AuthService.authStateChanges);
  }

  /// Handle changes in authentication state
  void _handleAuthChanged(User? user) {
    if (user != null) {
      isLoggedIn.value = true;
      isEmailVerified.value = user.emailVerified;
      showVerificationScreen.value = !user.emailVerified;
    } else {
      isLoggedIn.value = false;
      isEmailVerified.value = false;
      showVerificationScreen.value = false;
    }
  }

  /// Register with email and password
  Future<bool> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      errorMessage.value = '';
      isLoading.value = true;

      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        errorMessage.value = 'Email and password cannot be empty';
        return false;
      }

      if (password != confirmPassword) {
        errorMessage.value = 'Passwords do not match';
        return false;
      }

      if (password.length < 6) {
        errorMessage.value = 'Password must be at least 6 characters';
        return false;
      }

      print('Starting registration for: $email');

      await AuthService.register(
        email: email,
        password: password,
      );

      print('User created, sending verification email...');

      // Send email verification
      try {
        await AuthService.sendEmailVerification();
        print('Verification email sent');
      } catch (e) {
        print('Error sending verification email: $e');
        errorMessage.value = 'Account created but failed to send verification email. Please try resending.';
      }

      // Create user profile in Firestore
      final user = AuthService.currentUser;
      if (user != null) {
        try {
          await UserService.createUser(
            uid: user.uid,
            email: email,
          );
          print('User profile created in Firestore');
        } catch (e) {
          print('Error creating user profile: $e');
          // Continue anyway - user can update profile later
        }
      }

      // Update verification screen flag and navigate
      print('Navigating to email verification screen');
      showVerificationScreen.value = true;
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAllNamed('/email-verification');
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      print('Registration error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      errorMessage.value = '';
      isLoading.value = true;

      if (email.isEmpty || password.isEmpty) {
        errorMessage.value = 'Email and password cannot be empty';
        return false;
      }

      await AuthService.login(
        email: email,
        password: password,
      );

      // Check if email is verified
      final isVerified = AuthService.isEmailVerified();
      isEmailVerified.value = isVerified;

      if (!isVerified) {
        // Email not verified - show verification screen
        showVerificationScreen.value = true;
        Get.offAllNamed('/email-verification');
        return true;
      }

      // Initialize profile controller with user data (optional - don't crash if fails)
      final user = AuthService.currentUser;
      if (user != null) {
        try {
          final userData = await UserService.getUser(user.uid);
          if (Get.isRegistered<ProfileController>()) {
            Get.find<ProfileController>().setUserFromAuth(userData);
          }
        } catch (e) {
          print('Error loading user profile: $e');
          // Continue without profile data
        }
      }

      // Navigate to home on successful login
      Get.offAllNamed('/');
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail({required String email}) async {
    try {
      errorMessage.value = '';
      isLoading.value = true;

      if (email.isEmpty) {
        errorMessage.value = 'Email cannot be empty';
        return false;
      }

      await AuthService.sendPasswordResetEmail(email: email);
      errorMessage.value = 'Password reset email sent. Check your inbox.';
      
      // Wait a moment then navigate back to login
      await Future.delayed(const Duration(seconds: 2));
      Get.back();
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if email is verified and navigate to home if true
  Future<void> checkEmailVerification() async {
    try {
      errorMessage.value = '';
      successMessage.value = '';
      
      // Reload user to check latest verification status
      await AuthService.reloadUser();
      
      final isVerified = AuthService.isEmailVerified();
      isEmailVerified.value = isVerified;
      
      if (isVerified) {
        // Email is verified, navigate to home
        successMessage.value = '✓ Email verified successfully!';
        showVerificationScreen.value = false;
        await Future.delayed(const Duration(milliseconds: 500));
        Get.offAllNamed('/');
      } else {
        errorMessage.value = 'Email not verified yet. Please check your inbox.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    }
  }

  /// Resend verification email
  Future<void> resendVerificationEmail() async {
    try {
      errorMessage.value = '';
      successMessage.value = '';
      isLoading.value = true;
      
      await AuthService.sendEmailVerification();
      successMessage.value = '✓ Verification email sent! Check your inbox.';
      
    } catch (e) {
      errorMessage.value = 'Failed to resend: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      errorMessage.value = '';
      isLoading.value = true;
      await AuthService.logout();
      Get.offAllNamed('/login');
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Clear error message
  void clearError() {
    errorMessage.value = '';
  }
}
