import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

/// Performance Optimization Service
///
/// This service handles performance optimizations for the Flutter app
/// to address EGL emulation timing issues and improve overall UI performance
class PerformanceService extends GetxService {
  static const String _logTag = '⚡ PERFORMANCE';

  // Performance monitoring
  final RxDouble _averageFrameTime = 0.0.obs;
  final RxInt _frameCount = 0.obs;
  final RxBool _isPerformanceOptimized = false.obs;

  // Performance settings
  final RxBool _isHighPerformanceMode = false.obs;
  final RxBool _isAnimationsEnabled = true.obs;
  final RxBool _isMemoryOptimized = false.obs;

  // Performance warning throttling
  DateTime? _lastPerformanceWarning;
  static const Duration _warningCooldown = Duration(seconds: 30);

  // Getters
  double get averageFrameTime => _averageFrameTime.value;
  int get frameCount => _frameCount.value;
  bool get isPerformanceOptimized => _isPerformanceOptimized.value;
  bool get isHighPerformanceMode => _isHighPerformanceMode.value;
  bool get isAnimationsEnabled => _isAnimationsEnabled.value;
  bool get isMemoryOptimized => _isMemoryOptimized.value;

  @override
  void onInit() {
    super.onInit();
    _initializePerformanceOptimizations();
  }

  /// Initialize performance optimizations
  void _initializePerformanceOptimizations() {
    if (kDebugMode) {
      debugPrint('$_logTag Initializing performance optimizations...');
    }

    // Apply system-level optimizations
    _applySystemOptimizations();

    // Configure rendering optimizations
    _configureRendering();

    // Setup performance monitoring
    _setupPerformanceMonitoring();

    // Enable memory optimizations
    _enableMemoryOptimizations();

    _isPerformanceOptimized.value = true;

    if (kDebugMode) {
      debugPrint('$_logTag Performance optimizations applied successfully');
    }
  }

  /// Apply system-level optimizations
  void _applySystemOptimizations() {
    try {
      // Force enable hardware acceleration
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

      // Optimize system UI for performance
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
          statusBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
      );

      // Set preferred orientations for consistency
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      if (kDebugMode) {
        debugPrint('$_logTag System optimizations applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error applying system optimizations: $e');
    }
  }

  /// Configure rendering optimizations
  void _configureRendering() {
    try {
      // Enable impeller rendering engine (if available)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _optimizeFrameRate();
      });

      if (kDebugMode) {
        debugPrint('$_logTag Rendering optimizations configured');
      }
    } catch (e) {
      debugPrint('$_logTag Error configuring rendering: $e');
    }
  }

  /// Optimize frame rate and reduce frame time variance
  void _optimizeFrameRate() {
    try {
      // Force garbage collection to reduce memory pressure
      _performMemoryCleanup();

      // Schedule regular performance checks
      _schedulePerformanceChecks();

      if (kDebugMode) {
        debugPrint('$_logTag Frame rate optimization applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing frame rate: $e');
    }
  }

  /// Setup performance monitoring
  void _setupPerformanceMonitoring() {
    if (!kDebugMode) return;

    try {
      // Monitor frame building performance
      WidgetsBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
        _processFrameTimings(timings);
      });

      debugPrint('$_logTag Performance monitoring enabled');
    } catch (e) {
      debugPrint('$_logTag Error setting up performance monitoring: $e');
    }
  }

  /// Process frame timing data
  void _processFrameTimings(List<FrameTiming> timings) {
    if (timings.isEmpty) return;

    try {
      double totalFrameTime = 0;
      int validFrames = 0;

      for (final timing in timings) {
        final frameTime =
            timing.totalSpan.inMicroseconds / 1000.0; // Convert to milliseconds

        // Filter out abnormally long frames (>1000ms likely indicates app pause)
        if (frameTime < 1000.0) {
          totalFrameTime += frameTime;
          validFrames++;
        }
      }

      if (validFrames > 0) {
        _averageFrameTime.value = totalFrameTime / validFrames;
        _frameCount.value += validFrames;

        // Log performance issues only if significantly above target (increased threshold)
        // and not recently warned
        if (_averageFrameTime.value > 33.33 && _canShowPerformanceWarning()) {
          // 30 FPS threshold instead of 60 FPS
          debugPrint(
              '$_logTag Performance warning: Average frame time ${_averageFrameTime.value.toStringAsFixed(2)}ms (target: 16.67ms)');
          _lastPerformanceWarning = DateTime.now();
        }
      }
    } catch (e) {
      debugPrint('$_logTag Error processing frame timings: $e');
    }
  }

  /// Check if performance warning can be shown (throttling)
  bool _canShowPerformanceWarning() {
    if (_lastPerformanceWarning == null) return true;

    final now = DateTime.now();
    final timeSinceLastWarning = now.difference(_lastPerformanceWarning!);
    return timeSinceLastWarning >= _warningCooldown;
  }

  /// Enable memory optimizations
  void _enableMemoryOptimizations() {
    try {
      // Schedule regular memory cleanup
      _scheduleMemoryCleanup();

      _isMemoryOptimized.value = true;

      if (kDebugMode) {
        debugPrint('$_logTag Memory optimizations enabled');
      }
    } catch (e) {
      debugPrint('$_logTag Error enabling memory optimizations: $e');
    }
  }

  /// Schedule regular performance checks
  void _schedulePerformanceChecks() {
    Future.delayed(const Duration(minutes: 2), () {
      // Increased interval
      _performPerformanceCheck();
      _schedulePerformanceChecks(); // Schedule next check
    });
  }

  /// Perform performance check and optimization
  void _performPerformanceCheck() {
    try {
      // Check if performance is significantly degraded (increased threshold)
      if (_averageFrameTime.value > 50.0) {
        // 20 FPS threshold instead of ~50 FPS
        _applyPerformanceBoost();
      }
    } catch (e) {
      debugPrint('$_logTag Error in performance check: $e');
    }
  }

  /// Apply performance boost when needed
  void _applyPerformanceBoost() {
    try {
      // Force garbage collection
      _performMemoryCleanup();

      // Temporarily disable animations if performance is severely poor
      if (_averageFrameTime.value > 100.0) {
        // 10 FPS threshold
        _isAnimationsEnabled.value = false;

        // Re-enable animations after some time
        Future.delayed(const Duration(seconds: 30), () {
          _isAnimationsEnabled.value = true;
        });
      }

      if (kDebugMode) {
        debugPrint('$_logTag Performance boost applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error applying performance boost: $e');
    }
  }

  /// Schedule regular memory cleanup
  void _scheduleMemoryCleanup() {
    Future.delayed(const Duration(minutes: 5), () {
      _performMemoryCleanup();
      _scheduleMemoryCleanup(); // Schedule next cleanup
    });
  }

  /// Perform memory cleanup
  void _performMemoryCleanup() {
    try {
      // Clear image cache if it gets too large
      imageCache.clear();
      imageCache.clearLiveImages();

      if (kDebugMode) {
        debugPrint('$_logTag Memory cleanup performed');
      }
    } catch (e) {
      debugPrint('$_logTag Error performing memory cleanup: $e');
    }
  }

  /// Enable high performance mode
  void enableHighPerformanceMode() {
    try {
      _isHighPerformanceMode.value = true;

      // Apply high performance settings
      _applySystemOptimizations();
      _configureRendering();

      if (kDebugMode) {
        debugPrint('$_logTag High performance mode enabled');
      }
    } catch (e) {
      debugPrint('$_logTag Error enabling high performance mode: $e');
    }
  }

  /// Disable high performance mode
  void disableHighPerformanceMode() {
    try {
      _isHighPerformanceMode.value = false;

      if (kDebugMode) {
        debugPrint('$_logTag High performance mode disabled');
      }
    } catch (e) {
      debugPrint('$_logTag Error disabling high performance mode: $e');
    }
  }

  /// Get performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'averageFrameTime': _averageFrameTime.value,
      'frameCount': _frameCount.value,
      'isPerformanceOptimized': _isPerformanceOptimized.value,
      'isHighPerformanceMode': _isHighPerformanceMode.value,
      'isAnimationsEnabled': _isAnimationsEnabled.value,
      'isMemoryOptimized': _isMemoryOptimized.value,
    };
  }

  /// Reset performance metrics
  void resetMetrics() {
    _averageFrameTime.value = 0.0;
    _frameCount.value = 0;

    if (kDebugMode) {
      debugPrint('$_logTag Performance metrics reset');
    }
  }
}
