/// Utility extensions for common operations
extension StringExtension on String {
  /// Capitalize the first letter of the string
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  /// Check if string is a valid email
  bool isValidEmail() {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(this);
  }
}

/// Number extension for rating formatting
extension DoubleExtension on double {
  /// Format rating to 1 decimal place
  String toRatingString() {
    return toStringAsFixed(1);
  }
}

/// List extension for safe operations
extension ListExtension<T> on List<T> {
  /// Get element at index safely, return null if out of bounds
  T? getOrNull(int index) {
    try {
      return this[index];
    } catch (e) {
      return null;
    }
  }
}
