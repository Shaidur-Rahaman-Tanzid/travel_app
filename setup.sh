#!/bin/bash
# Quick Start Script for Travel App
# Run this script to quickly set up and run the Travel App

echo "🌍 Travel App - Quick Start Setup"
echo "=================================="
echo ""

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Error: pubspec.yaml not found!"
    echo "Please run this script from the travel_app root directory"
    exit 1
fi

echo "✅ Found pubspec.yaml"
echo ""

# Step 1: Get dependencies
echo "📦 Step 1: Getting dependencies..."
echo ""
if flutter pub get; then
    echo "✅ Dependencies installed successfully"
else
    echo "❌ Failed to get dependencies"
    exit 1
fi
echo ""

# Step 2: Run flutter format (optional but recommended)
echo "📝 Step 2: Formatting code..."
dart format lib/ --set-exit-if-changed 2>/dev/null || true
echo "✅ Code formatted"
echo ""

# Step 3: Analyze code
echo "🔍 Step 3: Analyzing code..."
if dart analyze --no-fatal-infos lib/; then
    echo "✅ No critical issues found"
else
    echo "⚠️  Some issues found (see above)"
fi
echo ""

# Step 4: Provide next steps
echo "🚀 Step 4: Ready to run!"
echo ""
echo "Next steps:"
echo "1. (Optional) Add travel destination images to assets/images/"
echo "   See IMAGES_SETUP.md for details"
echo ""
echo "2. Run the app:"
echo "   flutter run"
echo ""
echo "3. Or build for specific platform:"
echo "   flutter build apk    (for Android)"
echo "   flutter build ios    (for iOS)"
echo ""
echo "📚 Documentation available:"
echo "   - TRAVEL_APP_README.md  (Complete guide)"
echo "   - DEVELOPER_GUIDE.md    (Quick reference)"
echo "   - ARCHITECTURE.md       (Architecture details)"
echo "   - IMAGES_SETUP.md       (Image configuration)"
echo ""
echo "✨ App is ready to launch!"
