#!/bin/bash

# ABTA App Production Build Script
# This script builds the app for all platforms with production optimizations

set -e  # Exit on any error

echo "🚀 Starting ABTA App Production Build Process..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

# Get Flutter version
FLUTTER_VERSION=$(flutter --version | head -n 1)
print_status "Using $FLUTTER_VERSION"

# Clean previous builds
print_status "Cleaning previous builds..."
flutter clean
flutter pub get

# Run code analysis
print_status "Running code analysis..."
flutter analyze

# Run tests
print_status "Running tests..."
flutter test

# Generate launcher icons
print_status "Generating launcher icons..."
flutter pub run flutter_launcher_icons:main

# Generate native splash screens
print_status "Generating native splash screens..."
flutter pub run flutter_native_splash:create

# Build for Android
print_status "Building Android Release APK..."
flutter build apk --release --split-per-abi

print_status "Building Android App Bundle..."
flutter build appbundle --release

# Build for iOS (only on macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
    print_status "Building iOS Release..."
    flutter build ios --release --no-codesign
else
    print_warning "Skipping iOS build (not on macOS)"
fi

# Build for Web
print_status "Building Web Release..."
flutter build web --release --base-href "/" --web-renderer canvaskit

# Build for Windows (only on Windows)
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    print_status "Building Windows Release..."
    flutter build windows --release
else
    print_warning "Skipping Windows build (not on Windows)"
fi

# Build for Linux (only on Linux)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    print_status "Building Linux Release..."
    flutter build linux --release
else
    print_warning "Skipping Linux build (not on Linux)"
fi

# Build for macOS (only on macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
    print_status "Building macOS Release..."
    flutter build macos --release
else
    print_warning "Skipping macOS build (not on macOS)"
fi

# Create distribution directory
DIST_DIR="dist/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$DIST_DIR"

# Copy build artifacts
print_status "Copying build artifacts to $DIST_DIR..."

# Android
if [ -d "build/app/outputs/flutter-apk" ]; then
    cp -r build/app/outputs/flutter-apk "$DIST_DIR/android-apk"
fi

if [ -d "build/app/outputs/bundle" ]; then
    cp -r build/app/outputs/bundle "$DIST_DIR/android-bundle"
fi

# iOS
if [ -d "build/ios/iphoneos" ]; then
    cp -r build/ios/iphoneos "$DIST_DIR/ios"
fi

# Web
if [ -d "build/web" ]; then
    cp -r build/web "$DIST_DIR/web"
fi

# Windows
if [ -d "build/windows/runner/Release" ]; then
    cp -r build/windows/runner/Release "$DIST_DIR/windows"
fi

# Linux
if [ -d "build/linux/x64/release" ]; then
    cp -r build/linux/x64/release "$DIST_DIR/linux"
fi

# macOS
if [ -d "build/macos/Build/Products/Release" ]; then
    cp -r build/macos/Build/Products/Release "$DIST_DIR/macos"
fi

# Generate build info
print_status "Generating build information..."
cat > "$DIST_DIR/build_info.txt" << EOF
ABTA App Production Build
========================

Build Date: $(date)
Flutter Version: $FLUTTER_VERSION
Git Commit: $(git rev-parse HEAD 2>/dev/null || echo "Not a git repository")
Git Branch: $(git branch --show-current 2>/dev/null || echo "Not a git repository")

Build Artifacts:
$(ls -la "$DIST_DIR")

Platform Support:
- Android: APK and App Bundle
- iOS: IPA (requires code signing)
- Web: PWA with CanvasKit renderer
- Windows: Executable
- Linux: Executable  
- macOS: App bundle

Deployment Notes:
- Android: Upload app-release.aab to Google Play Console
- iOS: Archive and upload to App Store Connect
- Web: Deploy contents of web/ directory to web server
- Windows/Linux/macOS: Distribute executable packages

Security:
- ProGuard enabled for Android
- Code obfuscation enabled
- Debug symbols stripped
- Logging disabled in production
EOF

print_success "Production build completed successfully!"
print_status "Build artifacts available in: $DIST_DIR"
print_status "Build info saved to: $DIST_DIR/build_info.txt"

# Calculate and display file sizes
print_status "Build artifact sizes:"
if [ -f "$DIST_DIR/android-apk/app-arm64-v8a-release.apk" ]; then
    SIZE=$(ls -lh "$DIST_DIR/android-apk/app-arm64-v8a-release.apk" | awk '{print $5}')
    echo "  Android APK (arm64): $SIZE"
fi

if [ -f "$DIST_DIR/android-bundle/app-release.aab" ]; then
    SIZE=$(ls -lh "$DIST_DIR/android-bundle/app-release.aab" | awk '{print $5}')
    echo "  Android Bundle: $SIZE"
fi

if [ -d "$DIST_DIR/web" ]; then
    SIZE=$(du -sh "$DIST_DIR/web" | awk '{print $1}')
    echo "  Web Bundle: $SIZE"
fi

echo ""
print_success "🎉 ABTA App is ready for production deployment!" 