@echo off
REM Quick Start Script for Travel App (Windows)
REM Run this script to quickly set up and run the Travel App

echo.
echo 🌍 Travel App - Quick Start Setup
echo ==================================
echo.

REM Check if we're in the right directory
if not exist "pubspec.yaml" (
    echo ❌ Error: pubspec.yaml not found!
    echo Please run this script from the travel_app root directory
    pause
    exit /b 1
)

echo ✅ Found pubspec.yaml
echo.

REM Step 1: Get dependencies
echo 📦 Step 1: Getting dependencies...
echo.
flutter pub get
if errorlevel 1 (
    echo ❌ Failed to get dependencies
    pause
    exit /b 1
)
echo ✅ Dependencies installed successfully
echo.

REM Step 2: Run flutter format (optional)
echo 📝 Step 2: Formatting code...
dart format lib/ >nul 2>&1
echo ✅ Code formatted
echo.

REM Step 3: Analyze code
echo 🔍 Step 3: Analyzing code...
dart analyze --no-fatal-infos lib/
echo ✅ Analysis complete
echo.

REM Step 4: Provide next steps
echo 🚀 Step 4: Ready to run!
echo.
echo Next steps:
echo 1. (Optional) Add travel destination images to assets/images/
echo    See IMAGES_SETUP.md for details
echo.
echo 2. Run the app:
echo    flutter run
echo.
echo 3. Or build for specific platform:
echo    flutter build apk    (for Android)
echo    flutter build windows (for Windows)
echo    flutter build web    (for Web)
echo.
echo 📚 Documentation available:
echo    - TRAVEL_APP_README.md  (Complete guide)
echo    - DEVELOPER_GUIDE.md    (Quick reference)
echo    - ARCHITECTURE.md       (Architecture details)
echo    - IMAGES_SETUP.md       (Image configuration)
echo.
echo ✨ App is ready to launch!
echo.
pause
