# ABTA (All Bharatiya Transport Association) App

A comprehensive Flutter application for the transport industry in India, connecting truck drivers, fleet owners, brokers, and transporters.

## 🚛 Overview

The ABTA app is a robust, feature-rich mobile application designed to streamline the transport and logistics ecosystem in India. It provides a unified platform for different stakeholders in the transport industry to connect, search, and collaborate effectively.

## ✨ Key Features

### 🔍 **Unified Search System**
- **Multi-user Type Search**: Search for drivers, fleet owners, brokers, and transporters
- **Advanced Filtering**: Filter by location, vehicle type, rating, experience, and more
- **Real-time Results**: Dynamic search with instant filtering and sorting
- **Smart Suggestions**: Context-aware search recommendations

### 👥 **User Management**
- **Role-based Access**: Different interfaces for different user types
- **Profile Management**: Comprehensive user profiles with verification status
- **Authentication**: Secure login system using MSG91 OTP integration
- **Multi-language Support**: Support for multiple Indian languages

### 🎨 **Modern UI/UX**
- **Dark/Light Theme**: Automatic theme switching with user preferences
- **Responsive Design**: Optimized for different screen sizes
- **Material Design 3**: Latest design principles with beautiful animations
- **Accessibility**: WCAG compliant design for inclusive user experience

### 🔧 **Technical Features**
- **Robust Architecture**: Clean architecture with GetX state management
- **Firebase Integration**: Real-time data synchronization
- **Offline Support**: Basic offline functionality for core features
- **Error Handling**: Comprehensive error handling and user feedback
- **Performance Optimized**: Efficient memory usage and fast load times

## 🏗️ Architecture

The app follows a clean, modular architecture:

```
lib/
├── bindings/          # Dependency injection bindings
├── config/            # App configuration and constants
├── controllers/       # Business logic controllers
├── mixins/            # Reusable functionality mixins
├── models/            # Data models and enums
├── routes/            # Navigation and routing
├── screens/           # Legacy screen widgets (being phased out)
├── services/          # Core services and API integrations
├── stores/            # Data persistence and caching
├── themes/            # Theme definitions and styling
├── utils/             # Utility functions and helpers
├── viewmodels/        # View-specific business logic
├── views/             # UI screens and widgets
├── widgets/           # Reusable UI components
└── main.dart          # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.17.0 or higher)
- Android Studio or VS Code
- Android SDK for Android development
- Xcode for iOS development (macOS only)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/abta_app.git
   cd abta_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Add your `google-services.json` for Android
   - Add your `GoogleService-Info.plist` for iOS
   - Update Firebase configuration in `lib/firebase_options.dart`

4. **Configure MSG91**
   - Update MSG91 credentials in the app configuration
   - See `MSG91_SETUP.md` for detailed setup instructions

5. **Run the app**
   ```bash
   # For debug mode
   flutter run

   # For web
   flutter run -d chrome

   # For release build
   flutter build apk --release
   ```

## 📱 User Types & Features

### 🚛 **Truck Drivers/Owners**
- **Profile Management**: Vehicle details, license information, experience
- **Route Preferences**: Preferred routes and availability status
- **Rating System**: Driver ratings and reviews from previous trips
- **Document Upload**: License, insurance, and vehicle documents

### 🏢 **Fleet Owners**
- **Fleet Management**: Multiple vehicle management
- **Driver Assignment**: Assign drivers to specific vehicles
- **Business Analytics**: Performance metrics and trip analytics
- **Bulk Operations**: Manage multiple vehicles and drivers

### 🤝 **Brokers**
- **Deal Management**: Track and manage freight deals
- **Client Network**: Maintain relationships with shippers and carriers
- **Commission Tracking**: Monitor earnings and payment status
- **Market Intelligence**: Access to transport rates and trends

### 🚚 **Transporters**
- **Service Portfolio**: Multiple transport service offerings
- **Route Network**: Extensive coverage areas and routes
- **Capacity Management**: Vehicle capacity and scheduling
- **Customer Management**: Client relationships and service history

## 🛠️ Technical Implementation

### State Management
- **GetX**: Reactive state management for efficient UI updates
- **Dependency Injection**: Service locator pattern for clean dependencies
- **Memory Management**: Proper disposal of controllers and streams

### Navigation
- **Named Routes**: Centralized route management
- **Route Guards**: Authentication and authorization middleware
- **Deep Linking**: Support for app deep links and web URLs
- **Back Navigation**: Intelligent back button handling

### Data Persistence
- **Local Storage**: GetStorage for preferences and settings
- **Cache Management**: Efficient caching with flutter_cache_manager
- **Offline Support**: Local data persistence for offline functionality

### Search & Filter System
- **Real-time Search**: Instant search with debouncing
- **Multi-criteria Filtering**: Complex filtering with multiple parameters
- **Sorting Options**: Customizable sorting by various criteria
- **Search History**: Recent searches and popular queries

### Performance Optimizations
- **Lazy Loading**: On-demand loading of data and images
- **Memory Optimization**: Efficient memory usage patterns
- **Build Optimization**: Optimized widget rebuilds
- **Image Caching**: Intelligent image loading and caching

## 🧪 Testing

The app includes comprehensive testing:

```bash
# Run all tests
flutter test

# Run integration tests
flutter test integration_test/

# Run specific test files
flutter test test/unit/services/search_filter_service_test.dart
```

## 📦 Build & Deployment

### Android
```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App Bundle for Play Store
flutter build appbundle --release
```

### iOS
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

### Web
```bash
# Build for web
flutter build web --release
```

## 🐛 Troubleshooting

### Common Issues

1. **Firebase Connection Issues**
   - Ensure `google-services.json` is properly configured
   - Check Firebase project settings
   - Verify SHA fingerprints in Firebase console

2. **MSG91 OTP Issues**
   - Verify MSG91 API credentials
   - Check network connectivity
   - Ensure phone number format is correct

3. **Build Issues**
   - Run `flutter clean && flutter pub get`
   - Update Flutter SDK to latest stable version
   - Check platform-specific requirements

### Performance Issues
- Enable R8/ProGuard for release builds
- Optimize images and assets
- Monitor memory usage in debug mode

## 📝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
- Follow Dart/Flutter style guide
- Use meaningful variable and function names
- Write comprehensive comments for complex logic
- Maintain consistent formatting with `dart format`

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Support

For support and questions:
- Create an issue on GitHub
- Contact the development team
- Check documentation in the `docs/` folder

## 🎯 Roadmap

### Current Version (v1.0.0)
- ✅ Basic user management
- ✅ Search and filter functionality
- ✅ Multi-language support
- ✅ Theme system
- ✅ Firebase integration

### Future Versions
- 🔄 **v1.1.0**: Enhanced analytics and reporting
- 🔄 **v1.2.0**: Real-time messaging system
- 🔄 **v1.3.0**: Advanced fleet management tools
- 🔄 **v2.0.0**: AI-powered route optimization

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- GetX team for reactive state management
- Firebase team for backend services
- MSG91 for OTP services
- All contributors and testers

---

**Made with ❤️ for the Indian Transport Industry**
