# Travel App - User & Developer Guide

## 🎯 Quick Start

### Running the App
```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Run on specific device
flutter run -d [device-id]

# Build for Android
flutter build apk

# Build for iOS
flutter build ios
```

## 👤 For End Users

### 1. Browse Destinations
- **Home Screen**: Shows all available travel destinations
- **Search**: Use the search bar to find by destination name
- **Scroll**: Browse through all available options
- **Cards**: Each card shows destination name and image

### 2. Filter & Explore
- **Categories**: Tap category chips to filter by type
  - Adventure
  - Beach
  - Mountain
  - Cultural
  - Historical
  - Nature
- **Budget Filter**: Select your budget range
- **Combined Filters**: Use multiple filters together

### 3. Save Favorites
- **Heart Icon**: Tap the heart on any card to favorite
- **Favorites Tab**: View all saved destinations
- **Count**: See total favorites in drawer

### 4. Plan Your Tour
- **Open Drawer**: Swipe left or tap menu
- **Tour Plan**: Tap "Tour Plan" to see your itinerary
- **Add Destinations**: Heart icon also adds to tour plan
- **View Stats**: See total days and estimated budget
- **Clear Plan**: Remove all destinations at once

### 5. Customize Experience
- **Open Drawer**: Access all settings
- **Budget Settings**: Adjust max daily budget with slider
- **Theme Settings**: Choose light, dark, or system theme
- **Filters**: Toggle "Favorites only" or "Beginner friendly"

### 6. View Details
- **Tap Destination**: See complete information
- **Full Description**: Learn about the destination
- **Detailed Stats**: Budget, difficulty, duration details
- **Back Button**: Return to main list

## 👨‍💻 For Developers

### File Organization

#### Controllers (`lib/modules/travel/controllers/`)
```dart
// travel_controller.dart
- searchDestinations()
- filterByCategory()
- filterByBudget()
- getDestinationById()

// settings_controller.dart
- setThemeMode()
- toggleTheme()
- setMaxBudgetPerDay()
- addToTourPlan()
- clearTourPlan()

// favorites_controller.dart
- toggleFavorite()
- isFavorited()
- clearFavorites()
```

#### Views (`lib/modules/travel/views/`)
```dart
// home_view.dart - Main destination list
// details_view.dart - Destination details
// favorites_view.dart - Saved destinations
// bottom_nav_view.dart - Navigation structure
```

#### Widgets (`lib/modules/travel/widgets/`)
```dart
// app_drawer.dart - Navigation & settings drawer
// travel_card.dart - Destination card component
// search_filter_bar.dart - Search & category filters
```

### Adding New Features

#### 1. Add a New Filter
```dart
// In settings_controller.dart
final myFilter = RxBool(false);

void toggleMyFilter() {
  myFilter.toggle();
}

// In travel_controller.dart
Rx<List<Travel>> get filteredDestinations {
  return Rx(_filterDestinations());
}

List<Travel> _filterDestinations() {
  var list = travels;
  if (settingsController.myFilter.value) {
    list = list.where((t) => t.hasMyFilter).toList();
  }
  return list;
}
```

#### 2. Add a New Route
```dart
// In app_routes.dart
static const String newFeature = '/new-feature';

// In app_pages.dart
GetPage(
  name: AppRoutes.newFeature,
  page: () => const NewFeatureView(),
)
```

#### 3. Add a New Controller
```dart
// new_controller.dart
class NewController extends GetxController {
  // Add observables
  final items = <Item>[].obs;
  
  // Add methods
  void addItem(Item item) {
    items.add(item);
  }
  
  @override
  void onInit() {
    super.onInit();
    // Initialize data
  }
}

// In home_view.dart or where needed
final controller = Get.put(NewController());
```

### Common Tasks

#### Update Drawer Menu Items
Edit `app_drawer.dart` - Add new `ListTile` or `ExpansionTile`

#### Modify Theme Colors
Edit `core/theme/app_theme.dart` - Update color definitions

#### Add New Destination Data
Edit `data/local_data/travel_destinations.dart` - Add travel entries

#### Change App Constants
Edit `core/constants/app_constants.dart` - Update string constants

### Testing Features

#### Test Theme Switching
1. Open drawer
2. Expand "Theme Settings"
3. Tap Light/Dark/System
4. Verify colors change throughout app

#### Test Budget Filtering
1. Use budget dropdown
2. Select range
3. Verify cards filter correctly
4. Check drawer shows selected budget

#### Test Tour Planning
1. Open drawer
2. Note "Planned" count
3. Add destinations (heart icon)
4. Open Tour Plan dialog
5. Verify stats calculate correctly

#### Test Favorites
1. Tap heart icon on cards
2. Open Favorites tab
3. Verify cards appear
4. Check count in drawer
5. Tap heart again to remove

### Performance Tips

1. **Images**: Use `cached_network_image` for network images
2. **Lists**: Use `ListView.builder()` for large lists
3. **Rebuilds**: Minimize `Obx()` widget scope
4. **Controllers**: Use `GetX` for reactive updates
5. **Memory**: Dispose controllers properly in `onClose()`

### Debugging

#### Enable Debug Messages
```dart
// In main.dart
debugShowCheckedModeBanner: true,

// In Controllers
print('Debug: $variable');
```

#### Check GetX State
```dart
// Find controller
final controller = Get.find<TravelController>();
print(controller.travels.length);
```

#### View Route
```dart
print(Get.currentRoute);
```

## 📊 Architecture Patterns

### GetX Pattern
```dart
// Define observable
final counter = 0.obs;

// Update state
counter.value = 1;

// Watch for changes
counter.listen((value) => print('Count: $value'));

// Use in UI with Obx
Obx(() => Text(counter.toString()))
```

### MVC Pattern
```
Model (travel_model.dart)
  ↓
Controller (travel_controller.dart)
  ↓
View (home_view.dart)
```

## 🎨 Customization Guide

### Colors
Located in `core/theme/app_theme.dart`:
- `lightTheme` - Light mode colors
- `darkTheme` - Dark mode colors

### Strings
Located in `core/constants/app_constants.dart`:
- All UI text strings
- Titles and labels

### Styles
Located in widgets or theme:
- Font sizes
- Padding/margins
- Border radius
- Shadows

## 🔗 Dependencies

Key packages used:
- `get: ^4.x.x` - State management & routing
- `flutter: sdk:flutter` - Core framework
- `google_fonts: ^x.x.x` - Custom fonts

## 📱 Device Compatibility

- ✅ Android 5.0+ (API 21+)
- ✅ iOS 11.0+
- ✅ Web (with flutter web)
- ✅ All screen sizes supported

## 🆘 Troubleshooting

### App Won't Start
1. Run `flutter clean`
2. Run `flutter pub get`
3. Delete build folder
4. Run again

### GetX Can't Find Controller
1. Ensure controller is put in GetX before use
2. Check controller scope
3. Use `Get.find()` after `Get.put()`

### Images Not Showing
1. Check image paths in data
2. Ensure images exist in assets
3. Check pubspec.yaml assets section
4. Run `flutter clean` and rebuild

### Theme Not Changing
1. Check SettingsController is initialized
2. Verify `Obx()` wraps GetMaterialApp
3. Check ThemeMode is being set
4. Restart app

---

**Happy Coding! 🚀**
