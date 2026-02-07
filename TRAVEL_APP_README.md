# 🌍 Travel App - Offline Flutter Application

A fully offline, production-ready Flutter travel application built with **GetX** state management and **Clean Architecture** principles.

## ✨ Features

- ✅ **Offline-First**: No internet, API, or Firebase required
- ✅ **Modern UI**: Material 3 design with smooth animations
- ✅ **Hero Animations**: Beautiful transitions between screens
- ✅ **Responsive Design**: Works on all screen sizes
- ✅ **GetX State Management**: Efficient, lightweight state management
- ✅ **Clean Architecture**: Modular, scalable, maintainable code
- ✅ **Local Data**: Sample travel destinations stored in Dart lists
- ✅ **No Authentication**: No login/signup required

## 📱 App Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart       # App-wide constants
│   ├── theme/
│   │   └── app_theme.dart           # Material 3 theme configuration
│   ├── utils/
│   │   └── extensions.dart          # Useful Dart extensions
│   └── widgets/                     # Reusable widgets (if needed)
├── data/
│   ├── models/
│   │   └── travel_model.dart        # Travel destination model
│   └── local_data/
│       └── local_travel_data.dart   # Sample travel data
├── modules/
│   └── travel/
│       ├── bindings/
│       │   └── travel_binding.dart  # GetX dependency injection
│       ├── controllers/
│       │   └── travel_controller.dart # Business logic & state
│       ├── views/
│       │   ├── home_view.dart       # Home screen
│       │   └── details_view.dart    # Details screen
│       └── widgets/
│           └── travel_card.dart     # Reusable travel card widget
├── routes/
│   ├── app_routes.dart              # Route constants
│   └── app_pages.dart               # GetX route configuration
└── main.dart                        # App entry point
```

## 🎨 UI/UX Highlights

### Home Screen
- **Grid Layout**: 2-column responsive grid of travel destinations
- **Travel Cards**: Each card displays:
  - Destination image with hero animation
  - Place name and country
  - Short description
  - Star rating with review count
- **Pull-to-Refresh**: Easy refresh functionality
- **Loading & Error States**: Professional UX handling

### Details Screen
- **Hero Image**: Animated transition from card to full-screen image
- **SliverAppBar**: Collapsible app bar with smooth scrolling
- **Complete Information**:
  - Large hero image
  - Destination name and location
  - Rating and review count
  - Duration and best time to visit
  - Full long description
  - Attractions and activities as chips
- **Responsive Layout**: Adapts to all screen sizes

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Dart SDK
- Your favorite IDE (VS Code, Android Studio, or Xcode)

### Installation

1. **Clone or navigate to the project**:
   ```bash
   cd travel_app
   ```

2. **Get dependencies**:
   ```bash
   flutter pub get
   ```

3. **Add travel destination images** (optional):
   - Replace placeholder images in `assets/images/`:
     - `eiffel_tower.jpg`
     - `great_wall.jpg`
     - `statue_of_liberty.jpg`
     - `taj_mahal.jpg`
     - `big_ben.jpg`
     - `christ_redeemer.jpg`
   - The app will show placeholders if images are missing

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  get: ^4.6.6  # GetX for state management & routing
```

All dependencies are already configured in `pubspec.yaml`.

## 🧠 State Management (GetX)

### TravelController
Handles all travel-related business logic:
- Load travel destinations
- Filter travels by country
- Get top-rated destinations
- Select/deselect travels
- Refresh data

### Reactive State
Uses GetX observables for reactive UI updates:
```dart
final RxList<TravelModel> travels = <TravelModel>[].obs;
final RxBool isLoading = false.obs;
final RxString errorMessage = ''.obs;
```

### Dependency Injection
TravelBinding ensures proper dependency management:
```dart
Get.lazyPut<TravelController>(() => TravelController());
```

## 🎯 Navigation

GetX-based navigation with type-safe routing:

```dart
// Navigate to details screen
Get.toNamed(AppRoutes.details, arguments: travelId);

// Navigate back
Get.back();
```

## 💾 Data Management

### Travel Model
Complete travel destination information:
- ID, name, country
- Description (short and long)
- Image path
- Rating and reviews
- Best time to visit
- Attractions and duration

### LocalTravelData
Sample data with 6 famous travel destinations:
- Eiffel Tower (France)
- Great Wall of China (China)
- Statue of Liberty (USA)
- Taj Mahal (India)
- Big Ben (UK)
- Christ the Redeemer (Brazil)

## 🎨 Theming

### Material 3 Support
- Light and dark themes
- Seed color-based color scheme
- Smooth theme transitions
- System theme detection

### Customization
Edit `AppTheme` in `core/theme/app_theme.dart`:
```dart
static const Color seedColor = Color(0xFF6750A4);
```

## 🔧 Adding More Features

### Adding a New Travel Destination
Edit `local_travel_data.dart`:
```dart
TravelModel(
  id: 7,
  name: 'Destination Name',
  country: 'Country',
  description: 'Short description',
  longDescription: 'Long description...',
  image: 'assets/images/destination.jpg',
  rating: 4.8,
  reviews: 1234,
  bestTimeToVisit: 'Month - Month',
  attractions: ['Activity 1', 'Activity 2'],
  duration: '2-3 hours',
),
```

### Adding a New Screen
1. Create view in `modules/travel/views/`
2. Add route in `app_pages.dart`
3. Add route constant in `app_routes.dart`
4. Create binding if needed

## 📝 Code Quality

- ✅ Clean Architecture principles
- ✅ SOLID design principles
- ✅ Comprehensive comments
- ✅ Proper error handling
- ✅ Type-safe navigation
- ✅ Reactive UI patterns

## 🐛 Troubleshooting

### Images not showing
- Ensure image files exist in `assets/images/`
- Check `pubspec.yaml` has asset configuration
- Run `flutter pub get`

### Routes not working
- Verify route names in `AppRoutes`
- Check bindings in `AppPages`
- Ensure controller is properly injected

### State not updating
- Confirm variables are marked as `RxXxx` (reactive)
- Wrap UI with `Obx()` to observe changes
- Check controller is registered in binding

## 📚 Resources

- [Flutter Documentation](https://flutter.dev)
- [GetX Documentation](https://github.com/jonataslaw/getx)
- [Material 3 Design](https://m3.material.io/)

## 📄 License

This project is open source and available for personal and commercial use.

---

**Built with ❤️ using Flutter & GetX**
