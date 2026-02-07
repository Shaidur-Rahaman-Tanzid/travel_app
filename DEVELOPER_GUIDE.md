# 🛠️ Developer Quick Reference - Travel App

## Quick Start Commands

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Run with verbose logging
flutter run -v

# Build for Android
flutter build apk

# Build for iOS
flutter build ios

# Format code
dart format lib/

# Analyze code
dart analyze

# Run tests
flutter test
```

## File Structure Quick Reference

| Path | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, GetX configuration |
| `lib/core/` | Shared resources (theme, constants, utils) |
| `lib/data/` | Models and data layer |
| `lib/modules/travel/` | Feature module (controller, views, bindings) |
| `lib/routes/` | Navigation configuration |
| `assets/images/` | Image assets |

## Common Tasks

### Navigate to a Screen
```dart
// Unnamed route
Get.to(const DetailsView());

// Named route with arguments
Get.toNamed(AppRoutes.details, arguments: travelId);

// Replace screen
Get.offNamed(AppRoutes.home);

// Go back
Get.back();
```

### Access Controller
```dart
// In widgets (recommended)
class MyWidget extends GetView<TravelController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() => Text(controller.travels.length.toString()));
  }
}

// Manually in any context
final controller = Get.find<TravelController>();
```

### Update Reactive State
```dart
// Automatic UI update via Obx
controller.travels.value = newList;  // Full list update
controller.travels.add(newTravel);   // Add item
controller.travels.refresh();        // Force refresh
```

### Add New Travel Destination

1. Edit `lib/data/local_data/local_travel_data.dart`
2. Add TravelModel to the list
3. Add corresponding image to `assets/images/`

### Create New Screen

1. Create view file: `lib/modules/travel/views/new_view.dart`
2. Add route in `lib/routes/app_pages.dart`
3. Add route constant in `lib/routes/app_routes.dart`
4. Use binding for dependency injection

## GetX Basics

### Observable Variables
```dart
// Single value
final String name = 'John'.obs;

// List
final RxList<String> items = <String>[].obs;

// Map
final RxMap<String, dynamic> data = <String, dynamic>{}.obs;
```

### Reactive Widgets
```dart
// Updates automatically when observable changes
Obx(() => Text(controller.travels.length.toString()))

// Without Obx (manual rebuild needed)
controller.travels.value = newList;
```

### Dependency Injection
```dart
// Register controller
Get.put(MyController());

// Lazy load (on first use)
Get.lazyPut(() => MyController());

// Find existing controller
Get.find<MyController>();
```

## Customization Tips

### Change App Colors
Edit `lib/core/theme/app_theme.dart`:
```dart
static const Color seedColor = Color(0xFF6750A4); // Change this
```

### Change App Name
Edit `lib/core/constants/app_constants.dart`:
```dart
static const String appName = 'Travel App'; // Change this
```

### Add Animations
GetX has built-in transitions:
```dart
Transition.fadeIn
Transition.rightToLeft
Transition.leftToRight
Transition.upToDown
Transition.downToUp
Transition.circularReveal
```

## Performance Tips

1. **Use Obx wisely**: Only wrap widgets that need reactive updates
2. **LazyPut**: Use for controllers to save memory
3. **Dispose**: Clean up resources in `onClose()`
4. **Images**: Optimize image sizes before adding to assets
5. **Lists**: Use `gridDelegate` for large lists (already done)

## Debugging

### Check Controller State
```dart
// In controller
print('Travels: ${travels.length}');
print('Loading: ${isLoading.value}');
```

### Flutter DevTools
```bash
flutter pub global activate devtools
devtools
```

### Enable Verbose Logging
```bash
flutter run -v
```

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| Images not showing | Check `pubspec.yaml` assets path |
| Routes not found | Verify route names in `app_routes.dart` |
| Controller null | Ensure binding is in `getPages` |
| UI not updating | Wrap with `Obx()` and use `.obs` variables |
| Slow performance | Optimize images, use `GetBuilder` for non-reactive widgets |

## Testing

```dart
// Test controller
void main() {
  final controller = TravelController();
  
  test('Load travels', () {
    controller.loadTravelDestinations();
    expect(controller.travels.isNotEmpty, true);
  });
}
```

## Best Practices

✅ **Do**
- Use `GetView<TravelController>` for widgets
- Mark variables as `.obs` for reactivity
- Use GetX binding for dependency injection
- Keep controllers lightweight
- Separate UI, logic, and data layers

❌ **Don't**
- Mix state management approaches
- Use global state excessively
- Put business logic in widgets
- Forget to dispose controllers
- Hard-code values (use constants)

---

For more help, check the main README or GetX documentation.
