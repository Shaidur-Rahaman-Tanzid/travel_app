import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Get current user
  static User? get currentUser => _firebaseAuth.currentUser;

  // Check if user is authenticated
  static bool get isAuthenticated => _firebaseAuth.currentUser != null;

  // Stream of auth changes
  static Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Register a new user with email and password
  static Future<User?> register({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  /// Login with email and password
  static Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  /// Send email verification to current user
  static Future<void> sendEmailVerification() async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null) {
        if (!user.emailVerified) {
          print('Sending verification email to: ${user.email}');
          await user.sendEmailVerification();
          print('Verification email sent successfully');
        } else {
          print('Email already verified');
        }
      } else {
        throw 'No user logged in';
      }
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Exception in sendEmailVerification: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('Error in sendEmailVerification: $e');
      throw 'Failed to send verification email: $e';
    }
  }

  /// Send password reset email
  static Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  /// Reload user to check if email is verified
  static Future<void> reloadUser() async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.reload();
      }
    } catch (e) {
      throw 'Failed to reload user: $e';
    }
  }

  /// Check if email is verified
  static bool isEmailVerified() {
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  /// Sign out the current user
  static Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw 'Failed to logout: $e';
    }
  }

  /// Handle Firebase auth exceptions
  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak. Please use a stronger password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'The password is incorrect.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password authentication is not enabled.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
