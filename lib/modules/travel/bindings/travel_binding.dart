import 'package:get/get.dart';
import 'package:travel_app/modules/travel/controllers/travel_controller.dart';
import 'package:travel_app/modules/travel/controllers/favorites_controller.dart';
import 'package:travel_app/modules/travel/controllers/settings_controller.dart';
import 'package:travel_app/modules/travel/controllers/add_destination_controller.dart';
import 'package:travel_app/modules/travel/controllers/edit_destination_controller.dart';
import 'package:travel_app/modules/travel/controllers/reviews_controller.dart';
import 'package:travel_app/modules/travel/controllers/hotel_controller.dart';
import 'package:travel_app/modules/travel/controllers/transportation_controller.dart';
import 'package:travel_app/modules/profile/controllers/profile_controller.dart';

/// Travel Binding - Handles dependency injection for Travel module
/// This binding ensures that all dependencies are properly initialized and managed by GetX.
class TravelBinding extends Bindings {
  /// Called when the travel route is accessed
  @override
  void dependencies() {
    // Lazy put ensures the controller is only created when first accessed
    Get.lazyPut<TravelController>(
      () => TravelController(),
      fenix: true, // fenix: true means controller will be recreated after being disposed
    );
    
    Get.lazyPut<FavoritesController>(
      () => FavoritesController(),
      fenix: true,
    );

    Get.lazyPut<SettingsController>(
      () => SettingsController(),
      fenix: true,
    );

    Get.lazyPut<AddDestinationController>(
      () => AddDestinationController(),
      fenix: true,
    );

    Get.lazyPut<EditDestinationController>(
      () => EditDestinationController(),
      fenix: true,
    );

    Get.lazyPut<ProfileController>(
      () => ProfileController(),
      fenix: true,
    );

    Get.lazyPut<ReviewsController>(
      () => ReviewsController(),
      fenix: true,
    );

    Get.lazyPut<HotelController>(
      () => HotelController(),
      fenix: true,
    );

    Get.lazyPut<TransportationController>(
      () => TransportationController(),
      fenix: true,
    );
  }
}
