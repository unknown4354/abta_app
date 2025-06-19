#!/bin/bash

# ABTA App - Production Deployment Script
# This script ensures all security measures are in place before production deployment

set -e  # Exit on any error

echo "🚀 ABTA Production Deployment Script"
echo "======================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    print_error "This script must be run from the Flutter project root directory"
    exit 1
fi

echo "📋 Pre-deployment Security Checklist"
echo "======================================"

# 1. Check Firestore Rules
print_warning "Checking Firestore security rules..."
if grep -q "allow read, write: if true" firestore.rules; then
    print_error "SECURITY RISK: Development Firestore rules detected!"
    print_error "Please update firestore.rules with production-secure rules"
    exit 1
else
    print_status "Firestore security rules are production-ready"
fi

# 2. Check for test bypasses in auth controller
print_warning "Checking for test bypasses in authentication..."
if grep -q "testNumbers\|9876543210" lib/controllers/auth_controller_firebase.dart; then
    print_error "SECURITY RISK: Test number bypasses found in authentication!"
    print_error "Please remove all test bypasses from auth controller"
    exit 1
else
    print_status "No test bypasses found in authentication"
fi

# 3. Check reCAPTCHA configuration
print_warning "Checking reCAPTCHA configuration..."
if grep -q "BYPASS_RECAPTCHA.*true" android/app/build.gradle; then
    print_error "SECURITY RISK: reCAPTCHA bypass enabled!"
    print_error "Please disable all reCAPTCHA bypasses for production"
    exit 1
else
    print_status "reCAPTCHA properly configured for production"
fi

# 4. Check build configuration
print_warning "Checking Android build configuration..."
if grep -q "debuggable true" android/app/build.gradle; then
    if grep -A 20 "buildTypes" android/app/build.gradle | grep -A 10 "release" | grep -q "debuggable true"; then
        print_error "SECURITY RISK: Release build has debugging enabled!"
        exit 1
    fi
fi
print_status "Android build configuration is secure"

# 5. Run security tests
print_warning "Running security tests..."
if ! flutter test test/security_test.dart; then
    print_error "Security tests failed! Please fix all security issues before deployment"
    exit 1
else
    print_status "All security tests passed"
fi

# 6. Run all tests
print_warning "Running full test suite..."
if ! flutter test; then
    print_error "Some tests failed! Please fix all issues before deployment"
    exit 1
else
    print_status "All tests passed"
fi

# 7. Check for production signing
print_warning "Checking for production signing configuration..."
if [ ! -f "android/key.properties" ]; then
    print_warning "No key.properties found - using debug signing"
    print_warning "For production, please configure proper release signing"
else
    print_status "Production signing configuration found"
fi

# 8. Clean and get dependencies
print_warning "Cleaning project and getting dependencies..."
flutter clean
flutter pub get
print_status "Project cleaned and dependencies updated"

# 9. Build release versions
echo ""
echo "🏗️  Building Production Releases"
echo "================================="

# Android AAB for Play Store
print_warning "Building Android App Bundle for Google Play Store..."
if flutter build appbundle --release; then
    print_status "Android App Bundle built successfully"
    echo "📱 AAB location: build/app/outputs/bundle/release/app-release.aab"
else
    print_error "Failed to build Android App Bundle"
    exit 1
fi

# Android APK for direct distribution
print_warning "Building Android APK for direct distribution..."
if flutter build apk --release; then
    print_status "Android APK built successfully"
    echo "📱 APK location: build/app/outputs/flutter-apk/app-release.apk"
else
    print_error "Failed to build Android APK"
    exit 1
fi

# Web build
print_warning "Building Web version..."
if flutter build web --release; then
    print_status "Web build completed successfully"
    echo "🌐 Web build location: build/web/"
else
    print_error "Failed to build Web version"
    exit 1
fi

# Final security verification
echo ""
echo "🔐 Final Security Verification"
echo "=============================="

# Check AAB for security
print_warning "Verifying production build security..."
if unzip -l build/app/outputs/bundle/release/app-release.aab | grep -q "BUNDLE-METADATA"; then
    print_status "Production AAB structure verified"
else
    print_warning "AAB structure verification incomplete"
fi

# File size check
AAB_SIZE=$(du -h build/app/outputs/bundle/release/app-release.aab | cut -f1)
print_status "AAB file size: $AAB_SIZE"

APK_SIZE=$(du -h build/app/outputs/flutter-apk/app-release.apk | cut -f1)
print_status "APK file size: $APK_SIZE"

echo ""
echo "🎉 Production Build Completed Successfully!"
echo "=========================================="
echo ""
echo "📋 Deployment Checklist:"
echo "✅ Security tests passed"
echo "✅ Production builds created"
echo "✅ Firestore rules are secure"
echo "✅ No test bypasses in authentication"
echo "✅ reCAPTCHA properly configured"
echo "✅ Build configuration is secure"
echo ""
echo "📱 Ready for deployment to:"
echo "   • Google Play Store: build/app/outputs/bundle/release/app-release.aab"
echo "   • Direct APK distribution: build/app/outputs/flutter-apk/app-release.apk"
echo "   • Web hosting: build/web/"
echo ""
echo "🚨 IMPORTANT: Deploy Firestore rules before app release:"
echo "   firebase deploy --only firestore:rules"
echo ""
echo "✅ ABTA App is now ready for production deployment!" 