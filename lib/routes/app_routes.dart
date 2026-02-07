/// App routes - Defines all route paths in the application
class AppRoutes {
  // Private constructor to prevent instantiation
  AppRoutes._();

  // Splash route - determines next route based on auth state
  static const String splash = '/splash';

  // Auth routes
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String emailVerification = '/email-verification';

  // Profile routes
  static const String profileEdit = '/profile-edit';

  // App routes
  static const String home = '/';
  static const String details = '/details';
  static const String favorites = '/favorites';
  
  // Hotel routes
  static const String hotels = '/hotels';
  static const String hotelDetails = '/hotel-details';
  
  // Transportation routes
  static const String transportations = '/transportations';
  static const String transportationDetails = '/transportation-details';
  
  // Menu screens
  static const String myTrips = '/my-trips';
  static const String savedDestinations = '/saved-destinations';
  static const String settings = '/settings';
  static const String helpSupport = '/help-support';

  // Admin routes
  static const String addDestination = '/add-destination';
  static const String editDestination = '/edit-destination';
  static const String addHotel = '/add-hotel';
  static const String editHotel = '/edit-hotel';
  static const String addTransportation = '/add-transportation';
  static const String editTransportation = '/edit-transportation';
}
