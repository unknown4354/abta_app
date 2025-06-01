#!/bin/bash
# ABTA App Deployment Script
# This script optimizes and builds the ABTA app for production deployment

set -e # Exit on error

# Colors for console output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting ABTA app deployment process...${NC}"

# Check for required tools
command -v flutter >/dev/null 2>&1 || { echo -e "${RED}Flutter is required but not installed. Aborting.${NC}" >&2; exit 1; }
command -v convert >/dev/null 2>&1 || { echo -e "${YELLOW}ImageMagick not found. Image optimization will be skipped.${NC}" >&2; }

# Create directories
mkdir -p build/deploy
mkdir -p build/web-deploy

# Step 1: Clean up previous builds
echo -e "${GREEN}Cleaning previous builds...${NC}"
flutter clean

# Step 2: Get dependencies
echo -e "${GREEN}Getting dependencies...${NC}"
flutter pub get

# Step 3: Optimize images
if command -v convert >/dev/null 2>&1; then
  echo -e "${GREEN}Optimizing images...${NC}"
  
  # Create a directory for optimized images
  mkdir -p assets/images/optimized
  
  # Process PNG files
  find assets/images -name "*.png" -type f -print0 | while IFS= read -r -d $'\0' file; do
    filename=$(basename "$file")
    echo "Optimizing $filename"
    convert "$file" -strip -quality 85 "assets/images/optimized/$filename"
  done
  
  # Process JPG files
  find assets/images -name "*.jpg" -type f -print0 | while IFS= read -r -d $'\0' file; do
    filename=$(basename "$file")
    echo "Optimizing $filename"
    convert "$file" -strip -quality 80 "assets/images/optimized/$filename"
  done
fi

# Step 4: Analyze code for optimization opportunities
echo -e "${GREEN}Analyzing code for optimization...${NC}"
flutter analyze

# Step 5: Build for Android
echo -e "${GREEN}Building Android APK...${NC}"
flutter build apk --release --split-per-abi

# Step 6: Build Android App Bundle
echo -e "${GREEN}Building Android App Bundle...${NC}"
flutter build appbundle --release

# Step 7: Build for iOS
if [[ "$OSTYPE" == "darwin"* ]]; then
  echo -e "${GREEN}Building iOS app...${NC}"
  flutter build ios --release --no-codesign
else
  echo -e "${YELLOW}Skipping iOS build on non-macOS system${NC}"
fi

# Step 8: Build for Web
echo -e "${GREEN}Building Web app...${NC}"
flutter build web --release

# Step 9: Optimize web output
echo -e "${GREEN}Optimizing web output...${NC}"
if command -v gzip >/dev/null 2>&1; then
  # Compress files for web servers that support gzip content encoding
  find build/web -type f -name "*.js" -o -name "*.css" -o -name "*.html" | while read file; do
    gzip -9 -c "$file" > "$file.gz"
  done
fi

# Step 10: Copy to deployment directories
echo -e "${GREEN}Preparing deployment packages...${NC}"
cp -R build/app/outputs/flutter-apk/* build/deploy/
cp build/app/outputs/bundle/release/app-release.aab build/deploy/
cp -R build/web/* build/web-deploy/

# Step 11: Generate version information
echo -e "${GREEN}Generating version information...${NC}"
flutter --version > build/deploy/version.txt
echo "Build date: $(date)" >> build/deploy/version.txt

echo -e "${GREEN}Deployment build complete! Deployment files are in build/deploy and build/web-deploy directories.${NC}"
echo -e "${YELLOW}Don't forget to run the following checks before submitting to stores:${NC}"
echo "1. Test on multiple devices"
echo "2. Verify Firebase configuration"
echo "3. Check app size and performance"
echo "4. Update store listings and screenshots" 