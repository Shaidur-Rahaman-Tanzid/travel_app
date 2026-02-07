import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:travel_app/modules/auth/bindings/auth_binding.dart';
import 'package:travel_app/modules/auth/views/login_view.dart';
import 'package:travel_app/modules/auth/views/register_view.dart';
import 'package:travel_app/modules/auth/views/forgot_password_view.dart';
import 'package:travel_app/modules/auth/views/email_verification_view.dart';
import 'package:travel_app/modules/auth/views/splash_view.dart';
import 'package:travel_app/modules/profile/bindings/profile_binding.dart';
import 'package:travel_app/modules/profile/views/profile_edit_view.dart';
import 'package:travel_app/modules/travel/bindings/travel_binding.dart';
import 'package:travel_app/modules/travel/views/details_view.dart';
import 'package:travel_app/modules/travel/views/favorites_view.dart';
import 'package:travel_app/modules/travel/views/home_view.dart';
import 'package:travel_app/modules/travel/views/my_trips_view.dart';
import 'package:travel_app/modules/travel/views/saved_destinations_view.dart';
import 'package:travel_app/modules/travel/views/settings_view.dart';
import 'package:travel_app/modules/travel/views/help_support_view.dart';
import 'package:travel_app/modules/travel/views/add_destination_view.dart';
import 'package:travel_app/modules/travel/views/edit_destination_view.dart';
import 'package:travel_app/modules/travel/views/hotels_view.dart';
import 'package:travel_app/modules/travel/views/hotel_details_view.dart';
import 'package:travel_app/modules/travel/views/add_hotel_view.dart';
import 'package:travel_app/modules/travel/views/edit_hotel_view.dart';
import 'package:travel_app/modules/travel/views/transportations_view.dart';
import 'package:travel_app/modules/travel/views/transportation_details_view.dart';
import 'package:travel_app/modules/travel/views/add_transportation_view.dart';
import 'package:travel_app/modules/travel/views/edit_transportation_view.dart';
import 'package:travel_app/routes/app_routes.dart';

/// App pages - Defines all routes and their configurations in the application
/// Uses GetX for routing and dependency management
class AppPages {
  // Private constructor to prevent instantiation
  AppPages._();

  /// Initial route - where the app starts
  /// Splash screen checks authentication state and routes accordingly
  static String get initial {
    // Check if user is already logged in
    final user = FirebaseAuth.instance.currentUser;
    return user != null ? AppRoutes.splash : AppRoutes.splash;
    // Note: We always start with splash which will determine the actual route
  }

  /// List of all routes in the application
  static final pages = [
    // Splash screen - checks auth state
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // Auth routes
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.emailVerification,
      page: () => const EmailVerificationView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // Profile routes
    GetPage(
      name: AppRoutes.profileEdit,
      page: () => const ProfileEditView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // App routes
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: TravelBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.details,
      page: () => const DetailsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.favorites,
      page: () => const FavoritesView(),
      binding: TravelBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.hotels,
      page: () => const HotelsView(),
      binding: TravelBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.hotelDetails,
      page: () => const HotelDetailsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.transportations,
      page: () => const TransportationsView(),
      binding: TravelBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.transportationDetails,
      page: () => const TransportationDetailsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Menu screens
    GetPage(
      name: AppRoutes.myTrips,
      page: () => const MyTripsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.savedDestinations,
      page: () => const SavedDestinationsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.helpSupport,
      page: () => const HelpSupportView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Admin routes
    GetPage(
      name: AppRoutes.addDestination,
      page: () => const AddDestinationView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.editDestination,
      page: () => const EditDestinationView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.addHotel,
      page: () => const AddHotelView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.editHotel,
      page: () => const EditHotelView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.addTransportation,
      page: () => const AddTransportationView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.editTransportation,
      page: () => const EditTransportationView(),
      binding: TravelBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
