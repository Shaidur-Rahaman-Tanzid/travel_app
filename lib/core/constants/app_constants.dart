/// App constants - defines all constant values used throughout the application
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // App name
  static const String appName = 'Travel App';
  static const String appVersion = '1.0.0';

  // Screen titles
  static const String homeTitle = 'Travel Destinations';
  static const String detailsTitle = 'Details';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 16.0;
  static const double smallRadius = 12.0;
  static const double largeRadius = 24.0;

  // Image sizes
  static const double cardImageHeight = 200.0;
  static const double detailsImageHeight = 300.0;

  // Durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);

  // Default values
  static const int defaultDebounceTime = 1000;
  static const int defaultThrottleTime = 500;

  // Admin email
  static const String adminEmail = 'dinmohammadalamin123@gmail.com';
}
