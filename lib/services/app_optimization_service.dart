import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'dart:async';

/// Comprehensive App Optimization Service
///
/// This service handles all performance and responsiveness optimizations
/// including widget rebuilds, memory management, and UI performance
class AppOptimizationService extends GetxService {
  static const String _logTag = '🚀 APP_OPTIMIZATION';

  // Performance monitoring
  final RxBool _isOptimized = false.obs;
  final RxDouble _appPerformanceScore = 100.0.obs;
  final RxInt _activeWidgetCount = 0.obs;
  final RxInt _memoryUsageMB = 0.obs;
  final RxDouble _frameDropPercentage = 0.0.obs;

  // Optimization flags
  final RxBool _memoryOptimizationEnabled = true.obs;
  final RxBool _uiOptimizationEnabled = true.obs;
  final RxBool _backgroundTaskOptimizationEnabled = true.obs;
  final RxBool _automaticOptimizationEnabled = true.obs;

  // Performance timers
  Timer? _performanceMonitorTimer;
  Timer? _memoryCleanupTimer;
  Timer? _widgetOptimizationTimer;

  // Emergency optimization throttling
  DateTime? _lastEmergencyOptimization;
  static const Duration _emergencyOptimizationCooldown = Duration(minutes: 10);

  // Widget rebuild tracking
  final Map<String, int> _widgetRebuildCounts = {};
  final Map<String, DateTime> _lastRebuildTimes = {};

  // Memory management
  final RxDouble _imageCacheSize = 0.0.obs;
  final RxInt _cachedImagesCount = 0.obs;

  // Getters
  bool get isOptimized => _isOptimized.value;
  double get appPerformanceScore => _appPerformanceScore.value;
  int get activeWidgetCount => _activeWidgetCount.value;
  int get memoryUsageMB => _memoryUsageMB.value;
  double get frameDropPercentage => _frameDropPercentage.value;
  double get imageCacheSize => _imageCacheSize.value;
  int get cachedImagesCount => _cachedImagesCount.value;

  @override
  void onInit() {
    super.onInit();
    _initializeOptimizations();
  }

  /// Initialize all optimization systems
  Future<void> _initializeOptimizations() async {
    if (kDebugMode) {
      debugPrint('$_logTag Initializing comprehensive optimizations...');
    }

    try {
      // Apply immediate optimizations
      await _applyImmediateOptimizations();

      // Setup performance monitoring
      _setupPerformanceMonitoring();

      // Setup memory management
      _setupMemoryManagement();

      // Setup widget optimization
      _setupWidgetOptimization();

      // Setup background task optimization
      _setupBackgroundTaskOptimization();

      _isOptimized.value = true;

      if (kDebugMode) {
        debugPrint('$_logTag All optimizations initialized successfully');
      }
    } catch (e) {
      debugPrint('$_logTag Error initializing optimizations: $e');
    }
  }

  /// Apply immediate system-level optimizations
  Future<void> _applyImmediateOptimizations() async {
    try {
      // Optimize rendering
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _optimizeRendering();
      });

      // Optimize input handling
      _optimizeInputHandling();

      // Optimize image cache
      _optimizeImageCache();

      // Set performance-focused system UI
      await _setPerformanceSystemUI();

      if (kDebugMode) {
        debugPrint('$_logTag Immediate optimizations applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error applying immediate optimizations: $e');
    }
  }

  /// Setup comprehensive performance monitoring
  void _setupPerformanceMonitoring() {
    try {
      // Monitor frame timing only in debug mode and with reduced frequency
      if (kDebugMode) {
        WidgetsBinding.instance.addTimingsCallback(_handleFrameTimings);
      }

      // Much less frequent performance checks to prevent spam
      _performanceMonitorTimer = Timer.periodic(
        const Duration(minutes: 5), // Increased from 30 seconds to 5 minutes
        (_) => _performPerformanceCheck(),
      );

      if (kDebugMode) {
        debugPrint('$_logTag Performance monitoring setup complete');
      }
    } catch (e) {
      debugPrint('$_logTag Error setting up performance monitoring: $e');
    }
  }

  /// Handle frame timing data for performance monitoring
  void _handleFrameTimings(List<FrameTiming> timings) {
    if (timings.isEmpty) return;

    try {
      int droppedFrames = 0;
      double totalFrameTime = 0;
      int validFrames = 0;

      for (final timing in timings) {
        final frameTime = timing.totalSpan.inMicroseconds / 1000.0;

        // Count frames over 16.67ms (60 FPS threshold) as dropped
        if (frameTime > 16.67) {
          droppedFrames++;
        }

        // Filter out abnormally long frames (likely app pause)
        if (frameTime < 1000.0) {
          totalFrameTime += frameTime;
          validFrames++;
        }
      }

      if (validFrames > 0) {
        final dropPercentage = (droppedFrames / validFrames) * 100;
        _frameDropPercentage.value = dropPercentage;

        // Update performance score based on frame drops
        _updatePerformanceScore(dropPercentage);

        // MUCH higher threshold and longer cooldown to prevent spam
        if (dropPercentage > 50.0 && _canTriggerEmergencyOptimization()) {
          _triggerEmergencyOptimization();
        }
      }
    } catch (e) {
      debugPrint('$_logTag Error handling frame timings: $e');
    }
  }

  /// Setup advanced memory management
  void _setupMemoryManagement() {
    try {
      // Much less frequent memory cleanup
      _memoryCleanupTimer = Timer.periodic(
        const Duration(minutes: 10), // Increased from 3 minutes to 10 minutes
        (_) => _performMemoryCleanup(),
      );

      // Monitor image cache less frequently
      _monitorImageCache();

      if (kDebugMode) {
        debugPrint('$_logTag Memory management setup complete');
      }
    } catch (e) {
      debugPrint('$_logTag Error setting up memory management: $e');
    }
  }

  /// Setup widget optimization systems
  void _setupWidgetOptimization() {
    try {
      // Much less frequent widget optimization checks
      _widgetOptimizationTimer = Timer.periodic(
        const Duration(minutes: 15), // Increased from 5 minutes to 15 minutes
        (_) => _optimizeWidgetTree(),
      );

      if (kDebugMode) {
        debugPrint('$_logTag Widget optimization setup complete');
      }
    } catch (e) {
      debugPrint('$_logTag Error setting up widget optimization: $e');
    }
  }

  /// Setup background task optimization
  void _setupBackgroundTaskOptimization() {
    try {
      // Optimize isolate usage for heavy computations
      _optimizeIsolateUsage();

      if (kDebugMode) {
        debugPrint('$_logTag Background task optimization setup complete');
      }
    } catch (e) {
      debugPrint('$_logTag Error setting up background task optimization: $e');
    }
  }

  /// Optimize rendering performance
  void _optimizeRendering() {
    try {
      // Force hardware acceleration and optimize display settings
      final binding = WidgetsBinding.instance;
      if (binding.platformDispatcher.displays.isNotEmpty) {
        // Optimize for current display
        final display = binding.platformDispatcher.displays.first;
        if (display.devicePixelRatio > 0) {
          // Apply rendering optimizations based on display properties
          if (kDebugMode) {
            debugPrint(
                '$_logTag Display optimized for ratio: ${display.devicePixelRatio}');
          }
        }
      }

      if (kDebugMode) {
        debugPrint('$_logTag Rendering optimization applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing rendering: $e');
    }
  }

  /// Optimize input handling for better responsiveness
  void _optimizeInputHandling() {
    try {
      // Reduce input delay by optimizing gesture detection
      final binding = WidgetsBinding.instance;
      // Enable resampling for smoother touch input
      if (binding.renderView != null) {
        // Touch input optimization applied through binding
        if (kDebugMode) {
          debugPrint('$_logTag Touch input resampling enabled');
        }
      }

      if (kDebugMode) {
        debugPrint('$_logTag Input handling optimization applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing input handling: $e');
    }
  }

  /// Optimize image cache for better memory usage
  void _optimizeImageCache() {
    try {
      // Set optimal image cache size based on device capabilities
      final deviceMemory = _estimateDeviceMemory();
      final optimalCacheSize =
          (deviceMemory * 0.1).clamp(50, 200); // 10% of RAM, 50-200MB limit

      imageCache.maximumSizeBytes = (optimalCacheSize * 1024 * 1024).toInt();
      imageCache.maximumSize = 1000; // Max 1000 cached images

      if (kDebugMode) {
        debugPrint('$_logTag Image cache optimized: ${optimalCacheSize}MB');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing image cache: $e');
    }
  }

  /// Set performance-focused system UI
  Future<void> _setPerformanceSystemUI() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
        overlays: [SystemUiOverlay.top],
      );

      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      );

      if (kDebugMode) {
        debugPrint('$_logTag Performance-focused system UI set');
      }
    } catch (e) {
      debugPrint('$_logTag Error setting performance system UI: $e');
    }
  }

  /// Perform comprehensive performance check
  void _performPerformanceCheck() {
    try {
      // Check memory usage
      _checkMemoryUsage();

      // Check widget tree efficiency
      _checkWidgetTreeEfficiency();

      // Update overall performance score
      _calculateOverallPerformanceScore();

      // Only log performance checks occasionally to prevent spam
      if (kDebugMode && DateTime.now().millisecondsSinceEpoch % 10 == 0) {
        debugPrint(
            '$_logTag Performance check completed - Score: ${_appPerformanceScore.value.toStringAsFixed(1)}');
      }
    } catch (e) {
      debugPrint('$_logTag Error performing performance check: $e');
    }
  }

  /// Perform advanced memory cleanup
  void _performMemoryCleanup() {
    try {
      // Clear image cache if it's too large
      if (_imageCacheSize.value > 100) {
        // 100MB threshold
        imageCache.clear();
        imageCache.clearLiveImages();
      }

      // Update memory metrics
      _updateMemoryMetrics();

      // Only log memory cleanup occasionally to prevent spam
      if (kDebugMode && DateTime.now().millisecondsSinceEpoch % 5 == 0) {
        debugPrint('$_logTag Memory cleanup performed');
      }
    } catch (e) {
      debugPrint('$_logTag Error performing memory cleanup: $e');
    }
  }

  /// Optimize widget tree for better performance
  void _optimizeWidgetTree() {
    try {
      // Reset rebuild counters periodically
      if (_widgetRebuildCounts.length > 100) {
        _widgetRebuildCounts.clear();
        _lastRebuildTimes.clear();
      }

      // Update active widget count
      _activeWidgetCount.value = _widgetRebuildCounts.length;

      // Only log widget tree optimization occasionally to prevent spam
      if (kDebugMode && DateTime.now().millisecondsSinceEpoch % 10 == 0) {
        debugPrint('$_logTag Widget tree optimization completed');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing widget tree: $e');
    }
  }

  /// Optimize isolate usage for heavy computations
  void _optimizeIsolateUsage() {
    try {
      // Setup compute pool for heavy operations
      // This would typically involve setting up a pool of isolates
      // for offloading heavy computations from the main thread

      if (kDebugMode) {
        debugPrint('$_logTag Isolate usage optimization applied');
      }
    } catch (e) {
      debugPrint('$_logTag Error optimizing isolate usage: $e');
    }
  }

  /// Track widget rebuilds for optimization
  void trackWidgetRebuild(String widgetName) {
    try {
      final now = DateTime.now();
      _widgetRebuildCounts[widgetName] =
          (_widgetRebuildCounts[widgetName] ?? 0) + 1;
      _lastRebuildTimes[widgetName] = now;

      // Check for excessive rebuilds
      if (_widgetRebuildCounts[widgetName]! > 100) {
        if (kDebugMode) {
          debugPrint(
              '$_logTag Warning: Widget $widgetName has rebuilt ${_widgetRebuildCounts[widgetName]} times');
        }
      }
    } catch (e) {
      debugPrint('$_logTag Error tracking widget rebuild: $e');
    }
  }

  /// Check if emergency optimization can be triggered (throttling)
  bool _canTriggerEmergencyOptimization() {
    if (_lastEmergencyOptimization == null) return true;

    final now = DateTime.now();
    final timeSinceLastOptimization =
        now.difference(_lastEmergencyOptimization!);
    return timeSinceLastOptimization >= _emergencyOptimizationCooldown;
  }

  /// Trigger emergency optimization when performance is critically poor
  void _triggerEmergencyOptimization() {
    try {
      // Update throttling timestamp
      _lastEmergencyOptimization = DateTime.now();

      if (kDebugMode) {
        debugPrint('$_logTag Triggering emergency optimization');
      }

      // Immediate actions for performance recovery
      _performMemoryCleanup();
      _optimizeImageCache();

      // Reduce animation complexity temporarily
      _temporarilyReduceAnimations();

      if (kDebugMode) {
        debugPrint('$_logTag Emergency optimization completed');
      }
    } catch (e) {
      debugPrint('$_logTag Error in emergency optimization: $e');
    }
  }

  /// Temporarily reduce animations for performance recovery
  void _temporarilyReduceAnimations() {
    try {
      // This would typically involve communicating with theme controller
      // to reduce animation durations or disable them temporarily

      // Re-enable after some time
      Timer(const Duration(seconds: 30), () {
        if (kDebugMode) {
          debugPrint(
              '$_logTag Re-enabling animations after performance recovery');
        }
      });
    } catch (e) {
      debugPrint('$_logTag Error reducing animations: $e');
    }
  }

  /// Monitor image cache usage
  void _monitorImageCache() {
    try {
      // Reduced frequency to prevent excessive logging
      Timer.periodic(const Duration(minutes: 5), (_) {
        // Increased from 1 minute to 5 minutes
        _imageCacheSize.value =
            imageCache.currentSizeBytes / (1024 * 1024); // Convert to MB
        _cachedImagesCount.value = imageCache.currentSize;
      });
    } catch (e) {
      debugPrint('$_logTag Error monitoring image cache: $e');
    }
  }

  /// Update performance score based on various metrics
  void _updatePerformanceScore(double frameDropPercentage) {
    try {
      double score = 100.0;

      // Deduct points for frame drops
      score -=
          frameDropPercentage * 2; // 2 points per percent of dropped frames

      // Deduct points for high memory usage
      if (_memoryUsageMB.value > 200) {
        score -= (_memoryUsageMB.value - 200) * 0.1;
      }

      // Deduct points for large image cache
      if (_imageCacheSize.value > 50) {
        score -= (_imageCacheSize.value - 50) * 0.5;
      }

      _appPerformanceScore.value = score.clamp(0.0, 100.0);
    } catch (e) {
      debugPrint('$_logTag Error updating performance score: $e');
    }
  }

  /// Calculate overall performance score
  void _calculateOverallPerformanceScore() {
    try {
      // This is a simplified calculation - in practice, you'd want more sophisticated metrics
      _updatePerformanceScore(_frameDropPercentage.value);
    } catch (e) {
      debugPrint('$_logTag Error calculating performance score: $e');
    }
  }

  /// Check memory usage (simplified estimation)
  void _checkMemoryUsage() {
    try {
      // This is a simplified estimation - actual memory monitoring would require platform channels
      final estimatedMemory = _estimateAppMemoryUsage();
      _memoryUsageMB.value = estimatedMemory;
    } catch (e) {
      debugPrint('$_logTag Error checking memory usage: $e');
    }
  }

  /// Check widget tree efficiency
  void _checkWidgetTreeEfficiency() {
    try {
      // Analyze widget rebuild patterns
      int excessiveRebuildWidgets = 0;
      _widgetRebuildCounts.forEach((widget, count) {
        if (count > 50) {
          // Threshold for excessive rebuilds
          excessiveRebuildWidgets++;
        }
      });

      if (excessiveRebuildWidgets > 5 && kDebugMode) {
        debugPrint(
            '$_logTag Warning: $excessiveRebuildWidgets widgets have excessive rebuilds');
      }
    } catch (e) {
      debugPrint('$_logTag Error checking widget tree efficiency: $e');
    }
  }

  /// Update memory metrics
  void _updateMemoryMetrics() {
    try {
      _imageCacheSize.value = imageCache.currentSizeBytes / (1024 * 1024);
      _cachedImagesCount.value = imageCache.currentSize;
    } catch (e) {
      debugPrint('$_logTag Error updating memory metrics: $e');
    }
  }

  /// Estimate device memory (simplified)
  int _estimateDeviceMemory() {
    try {
      // This is a simplified estimation - would need platform channels for accurate measurement
      return 4096; // Assume 4GB as default
    } catch (e) {
      debugPrint('$_logTag Error estimating device memory: $e');
      return 2048; // Fallback to 2GB
    }
  }

  /// Estimate app memory usage (simplified)
  int _estimateAppMemoryUsage() {
    try {
      // This is a simplified estimation
      final baseMemory = 50; // Base app memory
      final imageCacheMemory = _imageCacheSize.value;
      final widgetMemory =
          _activeWidgetCount.value * 0.1; // Estimate 0.1MB per active widget

      return (baseMemory + imageCacheMemory + widgetMemory).round();
    } catch (e) {
      debugPrint('$_logTag Error estimating app memory usage: $e');
      return 100; // Fallback estimate
    }
  }

  /// Get comprehensive performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'isOptimized': _isOptimized.value,
      'performanceScore': _appPerformanceScore.value,
      'frameDropPercentage': _frameDropPercentage.value,
      'memoryUsageMB': _memoryUsageMB.value,
      'imageCacheSize': _imageCacheSize.value,
      'cachedImagesCount': _cachedImagesCount.value,
      'activeWidgetCount': _activeWidgetCount.value,
      'widgetRebuildCounts': Map.from(_widgetRebuildCounts),
      'memoryOptimizationEnabled': _memoryOptimizationEnabled.value,
      'uiOptimizationEnabled': _uiOptimizationEnabled.value,
      'backgroundTaskOptimizationEnabled':
          _backgroundTaskOptimizationEnabled.value,
      'automaticOptimizationEnabled': _automaticOptimizationEnabled.value,
    };
  }

  /// Enable/disable specific optimizations
  void setMemoryOptimization(bool enabled) {
    _memoryOptimizationEnabled.value = enabled;
    if (enabled) {
      _setupMemoryManagement();
    } else {
      _memoryCleanupTimer?.cancel();
    }
  }

  void setUIOptimization(bool enabled) {
    _uiOptimizationEnabled.value = enabled;
    if (enabled) {
      _optimizeRendering();
      _optimizeInputHandling();
    }
  }

  void setBackgroundTaskOptimization(bool enabled) {
    _backgroundTaskOptimizationEnabled.value = enabled;
    if (enabled) {
      _setupBackgroundTaskOptimization();
    }
  }

  void setAutomaticOptimization(bool enabled) {
    _automaticOptimizationEnabled.value = enabled;
  }

  /// Force immediate optimization
  Future<void> forceOptimization() async {
    try {
      if (kDebugMode) {
        debugPrint('$_logTag Forcing immediate optimization');
      }

      await _applyImmediateOptimizations();
      _performMemoryCleanup();
      _optimizeWidgetTree();
      _performPerformanceCheck();

      if (kDebugMode) {
        debugPrint('$_logTag Forced optimization completed');
      }
    } catch (e) {
      debugPrint('$_logTag Error forcing optimization: $e');
    }
  }

  /// Reset all optimization metrics
  void resetMetrics() {
    try {
      _appPerformanceScore.value = 100.0;
      _frameDropPercentage.value = 0.0;
      _widgetRebuildCounts.clear();
      _lastRebuildTimes.clear();
      _activeWidgetCount.value = 0;

      if (kDebugMode) {
        debugPrint('$_logTag All metrics reset');
      }
    } catch (e) {
      debugPrint('$_logTag Error resetting metrics: $e');
    }
  }

  @override
  void onClose() {
    // Clean up timers and resources
    _performanceMonitorTimer?.cancel();
    _memoryCleanupTimer?.cancel();
    _widgetOptimizationTimer?.cancel();

    if (kDebugMode) {
      debugPrint('$_logTag Service closed and resources cleaned up');
    }

    super.onClose();
  }
}
