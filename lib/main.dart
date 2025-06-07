import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'services/firebase_service.dart';
import 'services/navigation_service.dart';
import 'services/msg91_service.dart';
import 'services/auth_service_msg91.dart';
import 'services/logout_service.dart';
import 'services/search_filter_service.dart';
import 'services/user_database_service.dart';
import 'services/test_data_manager.dart';
import 'services/profile_service.dart';
import 'services/settings_service.dart';
import 'controllers/theme_controller.dart';
import 'controllers/auth_controller_msg91.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'package:get_storage/get_storage.dart';
import 'controllers/language_controller.dart';
import 'viewmodels/auth/login_viewmodel.dart';
import 'themes/app_theme.dart';
import 'config/translations.dart';

// Custom cache manager for the app
class AppCacheManager {
  static const key = 'abtaAppCache';
  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 100,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

// Safe debug print function that only prints in debug mode
void appPrint(String message) {
  if (kDebugMode) {
    debugPrint('[ABTA] $message');
  }
}

// Utility function to safely handle exceptions with logging
void handleError(dynamic error, [StackTrace? stackTrace]) {
  final errorMessage = error?.toString() ?? 'Unknown error';
  if (kDebugMode) {
    debugPrint('[ABTA ERROR] $errorMessage');
    if (stackTrace != null) {
      debugPrint('[ABTA STACK] $stackTrace');
    }
  }
  // Send to crash reporting service in production
  if (!kDebugMode) {
    try {
      // Note: Firebase Crashlytics will be initialized in Firebase setup
      // This is a placeholder for production error reporting
      debugPrint('[ABTA] Production error logged: $errorMessage');
    } catch (crashlyticsError) {
      debugPrint('[ABTA CRASHLYTICS ERROR] $crashlyticsError');
    }
  }
}

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize GetStorage
    await GetStorage.init();

    // Initialize Firebase
    final firebaseInitialized = await FirebaseService.initialize();
    if (!firebaseInitialized) {
      handleError('Failed to initialize Firebase');
    }

    // Initialize core services
    await Get.putAsync(() async => FirebaseService());
    await Get.putAsync(() async => NavigationService());

    // Initialize MSG91 services
    Get.put(MSG91Service(), permanent: true);
    Get.put(AuthServiceMSG91(), permanent: true);

    // Initialize other services
    Get.put(LogoutService(), permanent: true);

    // Initialize search and filter service
    Get.put(SearchFilterService(), permanent: true);

    // Initialize user database service
    Get.put(UserDatabaseService(), permanent: true);

    // Initialize test data manager
    Get.put(TestDataManager(), permanent: true);

    // Initialize profile service
    Get.put(ProfileService(), permanent: true);

    // Initialize controllers first (dependencies for services)
    Get.put(ThemeController(), permanent: true);
    Get.put(LanguageController(), permanent: true);
    Get.put(AuthControllerMSG91(), permanent: true);

    // Initialize settings service (depends on controllers)
    Get.put(SettingsService(), permanent: true);

    runApp(const ABTAApp());
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
    // Still try to run the app even if initialization fails
    runApp(const ABTAApp());
  }
}

/// Main ABTA Application Widget
///
/// This is the root widget of the application with robust navigation
/// and proper error handling.
class ABTAApp extends StatelessWidget {
  const ABTAApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LanguageController>(
          builder: (languageController) {
            return GetMaterialApp(
              title: 'ABTA',
              debugShowCheckedModeBanner: false,

              // Theme configuration
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeController.themeMode,

              // Navigation configuration
              initialRoute: AppPages.INITIAL,
              getPages: AppPages.routes,

              // Enhanced navigation settings
              defaultTransition: Transition.cupertino,
              transitionDuration: const Duration(milliseconds: 300),
              popGesture: true,
              enableLog: kDebugMode,

              // Add navigation observers for proper route tracking
              navigatorObservers: _getNavigatorObservers(),

              // Unknown route handling
              unknownRoute: GetPage(
                name: AppRoutes.NOT_FOUND,
                page: () => Scaffold(
                  body: Center(
                    child: Text('page_not_found'.tr),
                  ),
                ),
              ),

              // Localization - Use current language from controller
              fallbackLocale: const Locale('en', 'US'),
              locale: languageController.currentLanguage.locale,
              translations: AppTranslations(),

              // Global bindings
              builder: (context, child) {
                return MediaQuery(
                  // Ensure text scaling doesn't break the UI
                  data: MediaQuery.of(context).copyWith(
                    textScaleFactor:
                        MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.2),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },

              // Error handling
              routingCallback: (routing) {
                if (kDebugMode) {
                  appPrint(
                      '🧭 Navigation: ${routing?.current} -> ${routing?.previous}');
                }
              },
            );
          },
        );
      },
    );
  }

  List<NavigatorObserver> _getNavigatorObservers() {
    try {
      final navigationService = Get.find<NavigationService>();
      return [
        navigationService.routeObserver,
      ];
    } catch (e) {
      // NavigationService not yet initialized
      debugPrint('NavigationService not available for route observer: $e');
      return [];
    }
  }
}

/// Application Translations
///
/// Centralized translations for the application supporting multiple languages.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          'app_name': 'ABTA',
          'login': 'Login',
          'phone_number': 'Phone Number',
          'enter_phone': 'Enter your 10-digit number',
          'send_otp': 'SEND OTP',
          'verify_login': 'VERIFY & LOGIN',
          'language_preference': 'Language Preference',
          'continue': 'CONTINUE',
          'home': 'Home',
          'profile': 'Profile',
          'settings': 'Settings',
          'logout': 'Logout',
          'error': 'Error',
          'success': 'Success',
          'loading': 'Loading...',
          'retry': 'Retry',
          'cancel': 'Cancel',
          'ok': 'OK',
          'back': 'Back',
          'next': 'Next',
          'save': 'Save',
          'delete': 'Delete',
          'edit': 'Edit',
          'add': 'Add',
          'search': 'Search',
          'filter': 'Filter',
          'sort': 'Sort',
          'refresh': 'Refresh',
          'no_data': 'No data available',
          'network_error': 'Network error. Please check your connection.',
          'something_went_wrong': 'Something went wrong. Please try again.',
          'page_not_found': 'Page not found',
          'language': 'Language',
          'select_language': 'Select Language',
          'current_language': 'Current Language',
          'language_changed': 'Language Changed',
          'language_updated_to': 'Language updated to @language',
          'choose_your_language': 'Choose your preferred language',
          // Additional UI text
          'primary_button': 'Primary Button',
          'outlined_button': 'Outlined Button',
          'logging_out': 'Logging out...',
          'session_expiring': 'Session Expiring',
          'logout_now': 'Logout Now',
          'extend_session': 'Extend Session',
          'explore_features': 'EXPLORE FEATURES',
          'contact': 'Contact',
          'book_service': 'Book Service',
          'report_issue': 'Report Issue',
          'elevated': 'Elevated',
          'outlined': 'Outlined',
          'text': 'Text',
          'filled': 'Filled',
          'checkbox': 'Checkbox',
          'switch': 'Switch',
          'dark_theme_starts': 'Dark theme starts',
          'light_theme_starts': 'Light theme starts',
          'change_password': 'Change Password',
          'delete_account': 'Delete Account',
          'fleet_size': 'Fleet Size',
          'request_vehicle': 'Request Vehicle',
          'call': 'Call',
          'message': 'Message',
          'contact_broker': 'Contact Broker',
          'request_quote': 'Request Quote',
          'transporters': 'Transporters',
          'transporters_coming_soon': 'Transporters View - Coming Soon',
          'directory': 'Directory',
          'directory_coming_soon': 'Directory View - Coming Soon',
          'brokers': 'Brokers',
          'brokers_coming_soon': 'Brokers View - Coming Soon',
          'dismiss': 'Dismiss',
          'confirm_logout': 'Confirm Logout',
          'confirm_logout_message': 'Are you sure you want to logout?',
          'theme_demo': 'Theme Demo',
          'enter_text': 'Enter some text',
          'enter_text_here': 'Enter text here',
          'enter_full_name': 'Enter your full name',
          'enter_email': 'Enter your email address',
          'search_transporter':
              'Search for transporter by name, city, route...',
          'search_driver': 'Search for driver by name, city, route...',
          'search_broker': 'Search for broker by name, city, route...',
          'write_feedback': 'Write your feedback (optional)',
          'onboarding_placeholder': 'Onboarding View - To be implemented',
          'robust_otp_placeholder': 'Robust OTP View - To be implemented',
          'forgot_password_placeholder':
              'Forgot Password View - To be implemented',
          'edit_profile_placeholder': 'Edit Profile View - To be implemented',
          'about_placeholder': 'About View - To be implemented',
          'privacy_policy_placeholder':
              'Privacy Policy View - To be implemented',
          'terms_of_service_placeholder':
              'Terms of Service View - To be implemented',
          'dev_tools_placeholder': 'Dev Tools View - To be implemented',
        },
        'hi_IN': {
          'app_name': 'एबीटीए',
          'login': 'लॉगिन',
          'phone_number': 'फोन नंबर',
          'enter_phone': 'अपना 10 अंकों का नंबर दर्ज करें',
          'send_otp': 'ओटीपी भेजें',
          'verify_login': 'सत्यापित करें और लॉगिन करें',
          'language_preference': 'भाषा वरीयता',
          'continue': 'जारी रखें',
          'home': 'घर',
          'profile': 'प्रोफ़ाइल',
          'settings': 'सेटिंग्स',
          'logout': 'लॉगआउट',
          'error': 'त्रुटि',
          'success': 'सफलता',
          'loading': 'लोड हो रहा है...',
          'retry': 'पुनः प्रयास करें',
          'cancel': 'रद्द करें',
          'ok': 'ठीक है',
          'back': 'वापस',
          'next': 'अगला',
          'save': 'सेव करें',
          'delete': 'हटाएं',
          'edit': 'संपादित करें',
          'add': 'जोड़ें',
          'search': 'खोजें',
          'filter': 'फ़िल्टर',
          'sort': 'क्रमबद्ध करें',
          'refresh': 'रिफ्रेश',
          'no_data': 'कोई डेटा उपलब्ध नहीं',
          'network_error': 'नेटवर्क त्रुटि। कृपया अपना कनेक्शन जांचें।',
          'something_went_wrong': 'कुछ गलत हुआ। कृपया पुनः प्रयास करें।',
          'page_not_found': 'पृष्ठ नहीं मिला',
          'language': 'भाषा',
          'select_language': 'भाषा चुनें',
          'current_language': 'वर्तमान भाषा',
          'language_changed': 'भाषा बदली गई',
          'language_updated_to': 'भाषा @language में अपडेट की गई',
          'choose_your_language': 'अपनी पसंदीदा भाषा चुनें',
          // Additional UI text
          'primary_button': 'प्राथमिक बटन',
          'outlined_button': 'आउटलाइन बटन',
          'logging_out': 'लॉगआउट हो रहा है...',
          'session_expiring': 'सत्र समाप्त हो रहा है',
          'logout_now': 'अभी लॉगआउट करें',
          'extend_session': 'सत्र बढ़ाएं',
          'explore_features': 'फीचर्स एक्सप्लोर करें',
          'contact': 'संपर्क',
          'book_service': 'सेवा बुक करें',
          'report_issue': 'समस्या रिपोर्ट करें',
          'elevated': 'एलिवेटेड',
          'outlined': 'आउटलाइन',
          'text': 'टेक्स्ट',
          'filled': 'भरा हुआ',
          'checkbox': 'चेकबॉक्स',
          'switch': 'स्विच',
          'dark_theme_starts': 'डार्क थीम शुरू होता है',
          'light_theme_starts': 'लाइट थीम शुरू होता है',
          'change_password': 'पासवर्ड बदलें',
          'delete_account': 'खाता हटाएं',
          'fleet_size': 'फ्लीट का आकार',
          'request_vehicle': 'वाहन का अनुरोध करें',
          'call': 'कॉल',
          'message': 'संदेश',
          'contact_broker': 'ब्रोकर से संपर्क करें',
          'request_quote': 'कोटेशन का अनुरोध करें',
          'transporters': 'ट्रांसपोर्टर्स',
          'transporters_coming_soon': 'ट्रांसपोर्टर्स व्यू - जल्द आ रहा है',
          'directory': 'डायरेक्टरी',
          'directory_coming_soon': 'डायरेक्टरी व्यू - जल्द आ रहा है',
          'brokers': 'ब्रोकर्स',
          'brokers_coming_soon': 'ब्रोकर्स व्यू - जल्द आ रहा है',
          'dismiss': 'खारिज करें',
          'confirm_logout': 'लॉगआउट की पुष्टि करें',
          'confirm_logout_message': 'क्या आप वाकई लॉगआउट करना चाहते हैं?',
          'theme_demo': 'थीम डेमो',
          'enter_text': 'कुछ टेक्स्ट दर्ज करें',
          'enter_text_here': 'यहाँ टेक्स्ट दर्ज करें',
          'enter_full_name': 'अपना पूरा नाम दर्ज करें',
          'enter_email': 'अपना ईमेल पता दर्ज करें',
          'search_transporter': 'नाम, शहर, रूट से ट्रांसपोर्टर खोजें...',
          'search_driver': 'नाम, शहर, रूट से ड्राइवर खोजें...',
          'search_broker': 'नाम, शहर, रूट से ब्रोकर खोजें...',
          'write_feedback': 'अपनी फीडबैक लिखें (वैकल्पिक)',
          'onboarding_placeholder': 'ऑनबोर्डिंग व्यू - लागू किया जाना है',
          'robust_otp_placeholder': 'रोबस्ट OTP व्यू - लागू किया जाना है',
          'forgot_password_placeholder':
              'पासवर्ड भूल गए व्यू - लागू किया जाना है',
          'edit_profile_placeholder':
              'प्रोफाइल संपादित व्यू - लागू किया जाना है',
          'about_placeholder': 'हमारे बारे में व्यू - लागू किया जाना है',
          'privacy_policy_placeholder':
              'प्राइवेसी पॉलिसी व्यू - लागू किया जाना है',
          'terms_of_service_placeholder':
              'सेवा की शर्तें व्यू - लागू किया जाना है',
          'dev_tools_placeholder': 'डेव टूल्स व्यू - लागू किया जाना है',
        },
        'bn_IN': {
          'app_name': 'এবিটিএ',
          'login': 'লগইন',
          'phone_number': 'ফোন নম্বর',
          'enter_phone': 'আপনার ১০ সংখ্যার নম্বর লিখুন',
          'send_otp': 'ওটিপি পাঠান',
          'verify_login': 'যাচাই করুন এবং লগইন করুন',
          'language_preference': 'ভাষার পছন্দ',
          'continue': 'চালিয়ে যান',
          'home': 'হোম',
          'profile': 'প্রোফাইল',
          'settings': 'সেটিংস',
          'logout': 'লগআউট',
          'error': 'ত্রুটি',
          'success': 'সফল',
          'loading': 'লোড হচ্ছে...',
          'retry': 'পুনরায় চেষ্টা করুন',
          'cancel': 'বাতিল',
          'ok': 'ঠিক আছে',
          'back': 'ফিরে যান',
          'next': 'পরবর্তী',
          'save': 'সেভ',
          'delete': 'মুছুন',
          'edit': 'সম্পাদনা',
          'add': 'যোগ করুন',
          'search': 'খুঁজুন',
          'filter': 'ফিল্টার',
          'sort': 'সাজান',
          'refresh': 'রিফ্রেশ',
          'no_data': 'কন তথ্য উপলব্ধ নহীং',
          'network_error': 'নেটওয়ার্ক ত্রুটি। আপনার সংযোগ পরীক্ষা করুন।',
          'something_went_wrong': 'কিছু ভুল হয়েছে। আবার চেষ্টা করুন।',
          'page_not_found': 'পৃষ্ঠা পাওয়া যায়নি',
          'language': 'ভাষা',
          'select_language': 'ভাষা নির্বাচন করুন',
          'current_language': 'বর্তমান ভাষা',
          'language_changed': 'ভাষা পরিবর্তিত',
          'language_updated_to': 'ভাষা @language এ আপডেট করা হয়েছে',
          'choose_your_language': 'আপনার পছন্দের ভাষা বেছে নিন',
        },
        'te_IN': {
          'app_name': 'ఎబిటిఎ',
          'login': 'లాగిన్',
          'phone_number': 'ఫోన్ నంబర్',
          'enter_phone': 'మీ 10 అంకెల నంబర్ ఎంటర్ చేయండి',
          'send_otp': 'ఓటిపి పంపండి',
          'verify_login': 'వేరిఫై & లాగిన్',
          'language_preference': 'భాష ప్రాధాన్యత',
          'continue': 'కొనసాగించు',
          'home': 'హోమ్',
          'profile': 'ప్రొఫైల్',
          'settings': 'సెట్టింగ్స్',
          'logout': 'లాగౌట్',
          'error': 'లోపం',
          'success': 'విజయం',
          'loading': 'లోడ్ అవుతోంది...',
          'retry': 'మళ్లీ ప్రయత్నించండి',
          'cancel': 'రద్దు చేయి',
          'ok': 'సరే',
          'back': 'వెనుకకు',
          'next': 'తరువాత',
          'save': 'సేవ్ చేయి',
          'delete': 'తొలగించు',
          'edit': 'ఎడిట్ చేయి',
          'add': 'జోడించు',
          'search': 'వెతుకు',
          'filter': 'ఫిల్టర్',
          'sort': 'క్రమబద్ధీకరించు',
          'refresh': 'రిఫ్రెష్',
          'no_data': 'డేటా లేదు',
          'network_error': 'నెట్వర్క్ లోపం. మీ కనెక్షన్ చెక్ చేయండి.',
          'something_went_wrong':
              'ఏదో తప్పుజరిగింది. దయచేసి మళ్లీ ప్రయత్నించండి.',
          'page_not_found': 'పేజీ దొరకలేదు',
          'language': 'భాష',
          'select_language': 'భాష ఎంచుకోండి',
          'current_language': 'ప్రస్తుత భాష',
          'language_changed': 'భాష మార్చబడింది',
          'language_updated_to': 'భాష @language కు అప్డేట్ చేయబడింది',
          'choose_your_language': 'మీ ఇష్టమైన భాషను ఎంచుకోండి',
        },
        'mr_IN': {
          'app_name': 'एबीटीए',
          'login': 'लॉगिन',
          'phone_number': 'फोन नंबर',
          'enter_phone': 'आपला 10 अंकी नंबर एंटर करा',
          'send_otp': 'OTP पाठवा',
          'verify_login': 'सत्यापित करा आणि लॉगिन करा',
          'language_preference': 'भाषा पसंती',
          'continue': 'सुरू ठेवा',
          'home': 'मुख्यपृष्ठ',
          'profile': 'प्रोफाइल',
          'settings': 'सेटिंग्ज',
          'logout': 'लॉगआउट',
          'error': 'त्रुटी',
          'success': 'यश',
          'loading': 'लोड होत आहे...',
          'retry': 'पुन्हा प्रयत्न करा',
          'cancel': 'रद्द करा',
          'ok': 'ठीक आहे',
          'back': 'मागे',
          'next': 'पुढे',
          'save': 'सेव्ह करा',
          'delete': 'हटवा',
          'edit': 'संपादित करा',
          'add': 'जोडा',
          'search': 'शोधा',
          'filter': 'फिल्टर',
          'sort': 'क्रमवारी लावा',
          'refresh': 'रिफ्रेश',
          'no_data': 'डेटा उपलब्ध नाही',
          'network_error': 'नेटवर्क त्रुटी. कृपया आपले कनेक्शन तपासा.',
          'something_went_wrong': 'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.',
          'page_not_found': 'पृष्ठ सापडले नाही',
          'language': 'भाषा',
          'select_language': 'भाषा निवडा',
          'current_language': 'सद्याची भाषा',
          'language_changed': 'भाषा बदलली',
          'language_updated_to': 'भाषा @language मध्ये अपडेट केली',
          'choose_your_language': 'आपली आवडती भाषा निवडा',
        },
        'ta_IN': {
          'app_name': 'ஏபிடிஏ',
          'login': 'உள்நுழைவு',
          'phone_number': 'தொலைபேசி எண்',
          'enter_phone': 'உங்கள் 10 இலக்க எண்ணை உள்ளிடவும்',
          'send_otp': 'OTP அனுப்பவும்',
          'verify_login': 'சரிபார்த்து உள்நுழையவும்',
          'language_preference': 'மொழி விருப்பம்',
          'continue': 'தொடரவும்',
          'home': 'முகப்பு',
          'profile': 'சுயவிவரம்',
          'settings': 'அமைப்புகள்',
          'logout': 'வெளியேறு',
          'error': 'பிழை',
          'success': 'வெற்றி',
          'loading': 'லో஡్ அவుதோம்...',
          'retry': 'மீண்டும் முயற்சிக்கவும்',
          'cancel': 'ரத்து செய்',
          'ok': 'சரி',
          'back': 'பின்',
          'next': 'அடுத்து',
          'save': 'சேமி',
          'delete': 'நீக்கு',
          'edit': 'திருத்து',
          'add': 'சேர்',
          'search': 'தேடு',
          'filter': 'வடிகட்டி',
          'sort': 'வரிசைப்படுத்து',
          'refresh': 'புதுப்பி',
          'no_data': 'தரவு இல்லை',
          'network_error': 'நெட்வொர்க் பிழை. உங்கள் இணைப்பை சரிபார்க்கவும்.',
          'something_went_wrong':
              'ஏதோ தவறு நடந்துள்ளது. மீண்டும் முயற்சிக்கவும்.',
          'page_not_found': 'பக்கம் கிடைக்கவில்லை',
          'language': 'மொழி',
          'select_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
          'current_language': 'தற்போதைய மொழி',
          'language_changed': 'மொழி மாற்றப்பட்டது',
          'language_updated_to': 'மொழி @language ஆக புதுப்பிக்கப்பட்டது',
          'choose_your_language':
              'உங்கள் விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்',
        },
        'gu_IN': {
          'app_name': 'એબીટીએ',
          'login': 'લૉગિન',
          'phone_number': 'ફોન નંબર',
          'enter_phone': 'તમારો 10 અંકનો નંબર દાખલ કરો',
          'send_otp': 'OTP મોકલો',
          'verify_login': 'ચકાસો અને લૉગિન કરો',
          'language_preference': 'ભાષા પસંદગી',
          'continue': 'આગળ વધો',
          'home': 'હોમ',
          'profile': 'પ્રોફાઇલ',
          'settings': 'સેટિંગ્સ',
          'logout': 'લૉગઆઉટ',
          'error': 'ભૂલ',
          'success': 'સફળતા',
          'loading': 'લોડ કરી રહ્યું છે...',
          'retry': 'ફરી પ્રયાસ કરો',
          'cancel': 'રદ કરો',
          'ok': 'બરાબર',
          'back': 'પાછળ',
          'next': 'આગળ',
          'save': 'સેવ કરો',
          'delete': 'ડિલીટ કરો',
          'edit': 'એડિટ કરો',
          'add': 'ઉમેરો',
          'search': 'શોધો',
          'filter': 'ફિલ્ટર',
          'sort': 'ક્રમમાં ગોઠવો',
          'refresh': 'રિફ્રેશ',
          'no_data': 'કોઈ ડેટા નથી',
          'network_error': 'નેટવર્ક ભૂલ. કૃપા કરીને તમારું કનેક્શન ચકાસો.',
          'something_went_wrong': 'કંઈક ખોટું થયું. કૃપા કરીને ફરી પ્રયાસ કરો.',
          'page_not_found': 'પેજ મળ્યું નથી',
          'language': 'ભાષા',
          'select_language': 'ભાષા પસંદ કરો',
          'current_language': 'વર્તમાન ભાષા',
          'language_changed': 'ભાષા બદલાઈ ગઈ',
          'language_updated_to': 'ભાષા @language માં અપડેટ કરવામાં આવી',
          'choose_your_language': 'તમારી પસંદીદા ભાષા પસંદ કરો',
        },
        'kn_IN': {
          'app_name': 'ಎಬಿಟಿಎ',
          'login': 'ಲಾಗಿನ್',
          'phone_number': 'ಫೋನ್ ಸಂಖ್ಯೆ',
          'enter_phone': 'ನಿಮ್ಮ 10 ಅಂಕಿಯ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ',
          'send_otp': 'OTP ಕಳುಹಿಸಿ',
          'verify_login': 'ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಲಾಗಿನ್ ಮಾಡಿ',
          'language_preference': 'ಭಾಷಾ ಆದ್ಯತೆ',
          'continue': 'ಮುಂದುವರಿಸಿ',
          'home': 'ಮುಖ್ಯಪುಟ',
          'profile': 'ಪ್ರೊಫೈಲ್',
          'settings': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
          'logout': 'ಲಾಗೌಟ್',
          'error': 'ದೋಷ',
          'success': 'ಯಶಸ್ಸು',
          'loading': 'ಲೋಡ್ ಆಗುತ್ತಿದೆ...',
          'retry': 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ',
          'cancel': 'ರದ್ದುಮಾಡಿ',
          'ok': 'ಸರಿ',
          'back': 'ಹಿಂದೆ',
          'next': 'ಮುಂದೆ',
          'save': 'ಉಳಿಸಿ',
          'delete': 'ಅಳಿಸಿ',
          'edit': 'ಸಂಪಾದಿಸಿ',
          'add': 'ಸೇರಿಸಿ',
          'search': 'ಹುಡುಕಿ',
          'filter': 'ಫಿಲ್ಟರ್',
          'sort': 'ವರ್ಗೀಕರಿಸಿ',
          'refresh': 'ರಿಫ್ರೆಶ್',
          'no_data': 'ಯಾವುದೇ ಡೇಟಾ ಇಲ್ಲ',
          'network_error':
              'ನೆಟ್‌ವರ್ಕ್ ದೋಷ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ.',
          'something_went_wrong': 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
          'page_not_found': 'ಪುಟ ಸಿಗಲಿಲ್ಲ',
          'language': 'ಭಾಷೆ',
          'select_language': 'ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
          'current_language': 'ಪ್ರಸ್ತುತ ಭಾಷೆ',
          'language_changed': 'ಭಾಷೆ ಬದಲಾಯಿಸಲಾಗಿದೆ',
          'language_updated_to': 'ಭಾಷೆಯನ್ನು @language ಗೆ ಅಪ್‌ಡೇಟ್ ಮಾಡಲಾಗಿದೆ',
          'choose_your_language': 'ನಿಮ್ಮ ಆದ್ಯತೆಯ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
        },
        'ml_IN': {
          'app_name': 'എബിടിഎ',
          'login': 'ലോഗിൻ',
          'phone_number': 'ഫോൺ നമ്പർ',
          'enter_phone': 'നിങ്ങളുടെ 10 അക്ക നമ്പർ നൽകുക',
          'send_otp': 'OTP അയയ്ക്കുക',
          'verify_login': 'സ്ഥിരീകരിച്ച് ലോഗിൻ ചെയ്യുക',
          'language_preference': 'ഭാഷാ മുൻഗണന',
          'continue': 'തുടരുക',
          'home': 'ഹോം',
          'profile': 'പ്രൊഫൈൽ',
          'settings': 'സെറ്റിംഗുകൾ',
          'logout': 'ലോഗൗട്ട്',
          'error': 'പിശക്',
          'success': 'വിജയം',
          'loading': 'ലോഡ് ചെയ്യുന്നു...',
          'retry': 'വീണ്ടും ശ്രമിക്കുക',
          'cancel': 'റദ്ദാക്കുക',
          'ok': 'ശരി',
          'back': 'തിരികെ',
          'next': 'അടുത്തത്',
          'save': 'സേവ് ചെയ്യുക',
          'delete': 'ഇല്ലാതാക്കുക',
          'edit': 'എഡിറ്റ് ചെയ്യുക',
          'add': 'ചേർക്കുക',
          'search': 'തിരയുക',
          'filter': 'ഫിൽട്ടർ',
          'sort': 'ക്രമീകരിക്കുക',
          'refresh': 'റിഫ്രഷ്',
          'no_data': 'ഡാറ്റയില്ല',
          'network_error':
              'നെറ്റ്‌വർക്ക് പിശക്. നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക.',
          'something_went_wrong': 'എന്തോ തെറ്റ് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.',
          'page_not_found': 'പേജ് കണ്ടെത്തിയില്ല',
          'language': 'ഭാഷ',
          'select_language': 'ഭാഷ തിരഞ്ഞെടുക്കുക',
          'current_language': 'നിലവിലെ ഭാഷ',
          'language_changed': 'ഭാഷ മാറ്റി',
          'language_updated_to': 'ഭാഷ @language ലേക്ക് അപ്‌ഡേറ്റ് ചെയ്തു',
          'choose_your_language': 'നിങ്ങളുടെ ഇഷ്ട ഭാഷ തിരഞ്ഞെടുക്കുക',
        },
        'pa_IN': {
          'app_name': 'ਏਬੀਟੀਏ',
          'login': 'ਲਾਗਇਨ',
          'phone_number': 'ਫੋਨ ਨੰਬਰ',
          'enter_phone': 'ਆਪਣਾ 10 ਅੰਕ ਦਾ ਨੰਬਰ ਦਾਖਲ ਕਰੋ',
          'send_otp': 'OTP ਭੇਜੋ',
          'verify_login': 'ਤਸਦੀਕ ਕਰੋ ਅਤੇ ਲਾਗਇਨ ਕਰੋ',
          'language_preference': 'ਭਾਸ਼ਾ ਤਰਜੀਹ',
          'continue': 'ਜਾਰੀ ਰੱਖੋ',
          'home': 'ਘਰ',
          'profile': 'ਪ੍ਰੋਫਾਇਲ',
          'settings': 'ਸੈਟਿੰਗਜ਼',
          'logout': 'ਲਾਗਆਉਟ',
          'error': 'ਗਲਤੀ',
          'success': 'ਸਫਲਤਾ',
          'loading': 'ਲੋਡ ਹੋ ਰਿਹਾ ਹੈ...',
          'retry': 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ',
          'cancel': 'ਰੱਦ ਕਰੋ',
          'ok': 'ਠੀਕ ਹੈ',
          'back': 'ਵਾਪਸ',
          'next': 'ਅੱਗੇ',
          'save': 'ਸੇਵ ਕਰੋ',
          'delete': 'ਮਿਟਾਓ',
          'edit': 'ਸੰਪਾਦਨ',
          'add': 'ਸ਼ਾਮਲ ਕਰੋ',
          'search': 'ਖੋਜੋ',
          'filter': 'ਫਿਲਟਰ',
          'sort': 'ਕ੍ਰਮਬੱਧ ਕਰੋ',
          'refresh': 'ਰਿਫਰੈਸ਼',
          'no_data': 'ਕੋਈ ਡੇਟਾ ਨਹੀਂ',
          'network_error': 'ਨੈਟਵਰਕ ਗਲਤੀ। ਕਿਰਪਾ ਕਰਕੇ ਆਪਣਾ ਕਨੈਕਸ਼ਨ ਚੈਕ ਕਰੋ।',
          'something_went_wrong':
              'ਕੁਝ ਗਲਤ ਹੋਇਆ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।',
          'page_not_found': 'ਪੰਨਾ ਨਹੀਂ ਮਿਲਿਆ',
          'language': 'ਭਾਸ਼ਾ',
          'select_language': 'ਭਾਸ਼ਾ ਚੁਣੋ',
          'current_language': 'ਮੌਜੂਦਾ ਭਾਸ਼ਾ',
          'language_changed': 'ਭਾਸ਼ਾ ਬਦਲੀ ਗਈ',
          'language_updated_to': 'ਭਾਸ਼ਾ @language ਵਿੱਚ ਅਪਡੇਟ ਕੀਤੀ ਗਈ',
          'choose_your_language': 'ਆਪਣੀ ਪਸੰਦੀਦਾ ਭਾਸ਼ਾ ਚੁਣੋ',
        },
      };
}
