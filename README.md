# 🚛 ABTA (All Bharatiya Transport Association) App

> **India's Premier Transport Industry Platform** - Connecting drivers, fleet owners, brokers, and transporters across the nation.

[![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-2.17%2B-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-lightgrey.svg)]()

## 📱 Overview

The ABTA app is a comprehensive, production-ready Flutter application designed to revolutionize India's transport and logistics ecosystem. It provides a unified platform where truck drivers, fleet owners, transport brokers, and logistics companies can connect, search, and collaborate efficiently.

### 🎯 Mission
To digitize and modernize India's transport industry by providing a reliable, secure, and user-friendly platform that bridges the gap between transport service providers and seekers.

## ✨ Key Features

### 🔍 **Intelligent Search System**
- **Multi-stakeholder Search**: Find drivers, fleet owners, brokers, and transporters
- **Smart Filtering**: Advanced filters by location, vehicle type, rating, experience, capacity
- **Real-time Results**: Instant search with dynamic filtering and intelligent suggestions
- **Geo-location Support**: Location-based search and route optimization

### 👥 **Comprehensive User Management**
- **Role-based Access Control**: Customized interfaces for different user types
- **Profile Verification**: Document verification and rating system
- **Secure Authentication**: MSG91 OTP integration with multi-factor authentication
- **Multi-language Support**: Native support for Hindi, English, and regional languages

### 🎨 **Modern User Experience**
- **Material Design 3**: Latest design principles with beautiful animations
- **Dark/Light Theme**: Automatic theme switching with user preferences
- **Responsive Design**: Optimized for phones, tablets, and web browsers
- **Accessibility Compliant**: WCAG 2.1 AA compliant for inclusive design
- **Offline Support**: Core features work without internet connectivity

### 🛡️ **Enterprise-grade Security**
- **Data Encryption**: End-to-end encryption for sensitive data
- **Secure APIs**: JWT-based authentication and authorization
- **Privacy Compliant**: GDPR and Indian data protection law compliant
- **Fraud Prevention**: Advanced verification and reporting mechanisms

### 📊 **Business Intelligence**
- **Analytics Dashboard**: Comprehensive business metrics and insights
- **Performance Tracking**: KPI monitoring for service providers
- **Market Intelligence**: Transport rates and industry trends
- **Report Generation**: Detailed business and operational reports

## 🏗️ Technical Architecture

### **Clean Architecture Pattern**
```
📁 lib/
├── 🔗 bindings/          # Dependency injection & service locators
├── ⚙️  config/            # App configuration & environment settings
├── 🎮 controllers/       # Business logic & state management
├── 🔄 mixins/            # Reusable functionality patterns
├── 📊 models/            # Data models & serialization
├── 🛣️  routes/            # Navigation & deep linking
├── 🖥️  services/          # Core services & API integrations
├── 💾 stores/            # Data persistence & caching
├── 🎨 themes/            # UI themes & styling
├── 🛠️  utils/             # Helper functions & utilities
├── 🧠 viewmodels/        # View-specific business logic
├── 📱 views/             # UI screens & widgets
├── 🧩 widgets/           # Reusable UI components
└── 🚀 main.dart          # Application entry point
```

### **Technology Stack**
- **Frontend**: Flutter 3.0+ with Material Design 3
- **State Management**: GetX for reactive state management
- **Backend**: Firebase Firestore for real-time data
- **Authentication**: MSG91 OTP service
- **Storage**: GetStorage for local data persistence
- **Networking**: HTTP with retry mechanisms and caching
- **Maps**: Google Maps integration for location services

## 🚀 Quick Start

### Prerequisites
```bash
# Required software
Flutter SDK 3.0.0+
Dart SDK 2.17.0+
Android Studio / VS Code
Git
```

### Installation

1. **Clone the Repository**
   ```bash
   git clone https://github.com/abta/abta_app.git
   cd abta_app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Environment Setup**
   ```bash
   # Copy environment template
   cp .env.example .env
   
   # Configure your environment variables
   # - Firebase configuration
   # - MSG91 API keys
   # - Google Maps API key
   ```

4. **Firebase Configuration**
   ```bash
   # Add your Firebase configuration files:
   # android/app/google-services.json
   # ios/Runner/GoogleService-Info.plist
   # web/firebase-config.js
   ```

5. **Run the Application**
   ```bash
   # Development mode
   flutter run
   
   # Web development
   flutter run -d chrome
   
   # iOS Simulator
   flutter run -d ios
   ```

## 📱 Platform Support

| Platform | Status | Features |
|----------|--------|----------|
| 🤖 Android | ✅ Production Ready | Full feature set, ProGuard optimized |
| 🍎 iOS | ✅ Production Ready | Native iOS features, App Store ready |
| 🌐 Web | ✅ PWA Ready | Progressive Web App with offline support |
| 🖥️ Windows | ⚠️ Beta | Desktop application (experimental) |
| 🐧 Linux | ⚠️ Beta | Desktop application (experimental) |
| 🍎 macOS | ⚠️ Beta | Desktop application (experimental) |

## 👤 User Roles & Features

### 🚛 **Truck Drivers/Vehicle Owners**
- **Digital Profile**: License, vehicle details, experience, ratings
- **Job Management**: Find loads, track trips, manage earnings
- **Document Wallet**: Digital storage for all transport documents
- **Performance Analytics**: Trip history, earnings, efficiency metrics

### 🏢 **Fleet Owners**
- **Fleet Management**: Multi-vehicle operations and monitoring
- **Driver Management**: Hire, assign, and track driver performance
- **Business Analytics**: Revenue, utilization, and operational metrics
- **Maintenance Tracking**: Vehicle service schedules and costs

### 🤝 **Transport Brokers**
- **Deal Management**: Connect shippers with transporters
- **Commission Tracking**: Transparent earning calculations
- **Client Network**: Maintain relationships and service history
- **Market Intelligence**: Real-time rates and demand insights

### 🚚 **Transport Companies**
- **Service Portfolio**: Multiple service offerings and routes
- **Capacity Management**: Real-time vehicle availability
- **Customer Management**: Client relationships and service history
- **Operations Dashboard**: Comprehensive business overview

## 🛠️ Development

### **Code Quality**
```bash
# Run static analysis
flutter analyze

# Run all tests
flutter test

# Run integration tests
flutter test integration_test/

# Format code
dart format .

# Check for dependency issues
flutter pub deps
```

### **Performance Profiling**
```bash
# Profile app performance
flutter run --profile

# Web performance
flutter run -d chrome --web-renderer canvaskit

# Memory profiling
flutter run --profile --trace-startup
```

### **Debugging**
```bash
# Debug mode with hot reload
flutter run --debug

# Verbose logging
flutter run --verbose

# Inspector mode
flutter run --debug --dart-define=FLUTTER_INSPECTOR=true
```

## 🚀 Production Deployment

### **Automated Build Script**
```bash
# Make script executable
chmod +x scripts/build_production.sh

# Run production build
./scripts/build_production.sh
```

### **Manual Build Commands**

#### Android Production
```bash
# Generate signed APK
flutter build apk --release --split-per-abi

# Generate App Bundle for Play Store
flutter build appbundle --release

# Optimize APK size
flutter build apk --release --split-per-abi --target-platform android-arm64
```

#### iOS Production
```bash
# Build for App Store
flutter build ios --release

# Archive for distribution
xcodebuild -workspace ios/Runner.xcworkspace \
           -scheme Runner \
           -archivePath build/Runner.xcarchive \
           archive
```

#### Web Production
```bash
# Build optimized web version
flutter build web --release \
                  --web-renderer canvaskit \
                  --base-href "/" \
                  --csp

# Deploy to CDN
# Upload build/web/* to your web server
```

### **Deployment Checklist**

#### 🔐 Security
- [ ] Update API keys for production
- [ ] Enable ProGuard/R8 obfuscation
- [ ] Remove debug logging
- [ ] Enable HTTPS enforcement
- [ ] Configure proper CORS policies

#### 📊 Analytics & Monitoring
- [ ] Firebase Analytics configured
- [ ] Crashlytics error reporting enabled
- [ ] Performance monitoring active
- [ ] User engagement tracking setup

#### 🧪 Testing
- [ ] All unit tests passing
- [ ] Integration tests verified
- [ ] Performance benchmarks met
- [ ] Accessibility compliance tested
- [ ] Cross-platform compatibility verified

#### 📱 Store Preparation
- [ ] App icons optimized (all sizes)
- [ ] Screenshots updated
- [ ] Store listings translated
- [ ] Privacy policy updated
- [ ] Terms of service current

## 📈 Performance Optimizations

### **App Size Optimization**
- **APK Splitting**: Separate APKs for different architectures
- **Tree Shaking**: Remove unused code automatically
- **Asset Optimization**: Compressed images and fonts
- **Code Obfuscation**: Minified and obfuscated release builds

### **Runtime Performance**
- **Lazy Loading**: On-demand widget and data loading
- **Image Caching**: Intelligent image cache management
- **Memory Management**: Efficient memory usage patterns
- **Background Processing**: Non-blocking operations

### **Network Optimization**
- **Request Caching**: Intelligent API response caching
- **Compression**: GZIP compression for API calls
- **Offline Support**: Local data persistence
- **Retry Logic**: Automatic retry for failed requests

## 🧪 Testing Strategy

### **Test Coverage**
- **Unit Tests**: Business logic and utility functions
- **Widget Tests**: UI component behavior
- **Integration Tests**: End-to-end user flows
- **Golden Tests**: Visual regression testing

### **Testing Commands**
```bash
# Run all tests with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html

# Run performance tests
flutter drive --target=test_driver/app.dart
```

## 📚 API Documentation

### **Authentication Flow**
```dart
// Login with OTP
final response = await authService.sendOTP(phoneNumber);
final token = await authService.verifyOTP(otp);

// API calls with authentication
final headers = {'Authorization': 'Bearer $token'};
```

### **Search API**
```dart
// Search users by type and filters
final results = await searchService.searchUsers(
  userType: UserType.driver,
  location: 'Delhi',
  filters: {
    'vehicleType': 'truck',
    'rating': 4.0,
  },
);
```

## 🤝 Contributing

We welcome contributions from the community! Please read our [Contributing Guidelines](CONTRIBUTING.md) before submitting pull requests.

### **Development Setup**
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### **Code Standards**
- Follow [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Add documentation for public APIs
- Maintain test coverage above 80%

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### **Documentation**
- [API Documentation](docs/api.md)
- [Deployment Guide](docs/deployment.md)
- [Troubleshooting](docs/troubleshooting.md)

### **Community**
- **Issues**: [GitHub Issues](https://github.com/abta/abta_app/issues)
- **Discussions**: [GitHub Discussions](https://github.com/abta/abta_app/discussions)
- **Email**: support@abta.app

### **Professional Support**
For enterprise support and custom development, contact us at enterprise@abta.app

## 📋 Recent Updates

### **Latest Changes**
- **UI Improvements**: Removed search bar from main navigation for cleaner interface
- **Debug Cleanup**: Removed debug floating action buttons from search screens
- **Performance**: Optimized app navigation and reduced UI clutter

## 🎯 Roadmap

### **Version 2.0** (Q2 2024)
- [ ] Real-time GPS tracking
- [ ] In-app payments integration
- [ ] Advanced route optimization
- [ ] Machine learning recommendations

### **Version 2.1** (Q3 2024)
- [ ] IoT device integration
- [ ] Blockchain-based verification
- [ ] Advanced analytics dashboard
- [ ] Multi-tenant architecture

---

<div align="center">

**Built with ❤️ for India's Transport Industry**

[🌐 Website](https://abta.app) • [📧 Contact](mailto:info@abta.app) • [📱 Download](https://play.google.com/store/apps/details?id=com.abta.transport)

</div>
