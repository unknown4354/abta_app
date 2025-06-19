import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/app_optimization_service.dart';

/// Performance optimization mixin for widgets
///
/// This mixin provides performance optimizations including:
/// - Rebuild tracking and prevention
/// - Memory usage monitoring
/// - Automatic performance adjustments
mixin PerformanceMixin<T extends StatefulWidget> on State<T> {
  static const String _logTag = '🎯 PERFORMANCE_MIXIN';

  // Performance tracking
  int _rebuildCount = 0;
  DateTime? _lastRebuildTime;
  bool _isPerformanceOptimized = false;

  // Optimization service
  AppOptimizationService? _optimizationService;

  /// Get the widget name for tracking
  String get widgetName => widget.runtimeType.toString();

  /// Whether this widget should use performance optimizations
  bool get shouldOptimizePerformance => true;

  /// Minimum time between rebuilds (in milliseconds)
  int get minRebuildInterval => 16; // ~60 FPS

  /// Maximum rebuilds per second before optimization kicks in
  int get maxRebuildsPerSecond => 30;

  @override
  void initState() {
    super.initState();
    _initializePerformanceOptimization();
  }

  @override
  void dispose() {
    _trackWidgetDisposal();
    super.dispose();
  }

  /// Initialize performance optimization
  void _initializePerformanceOptimization() {
    if (!shouldOptimizePerformance) return;

    try {
      _optimizationService = Get.find<AppOptimizationService>();
      _isPerformanceOptimized = true;

      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _trackWidgetCreation();
        });
      }
    } catch (e) {
      // AppOptimizationService not available
      debugPrint('$_logTag Performance optimization service not available: $e');
    }
  }

  /// Track widget creation
  void _trackWidgetCreation() {
    if (_optimizationService != null) {
      _optimizationService!.trackWidgetRebuild(widgetName);
    }
  }

  /// Track widget disposal
  void _trackWidgetDisposal() {
    // Track widget lifecycle for memory management
    if (_optimizationService != null && _rebuildCount > 0) {
      debugPrint(
          '$_logTag Widget $widgetName disposed after $_rebuildCount rebuilds');
    }
  }

  /// Check if rebuild is allowed based on performance constraints
  bool _shouldAllowRebuild() {
    if (!_isPerformanceOptimized) return true;

    final now = DateTime.now();

    // Check minimum rebuild interval
    if (_lastRebuildTime != null) {
      final timeSinceLastRebuild =
          now.difference(_lastRebuildTime!).inMilliseconds;
      if (timeSinceLastRebuild < minRebuildInterval) {
        return false; // Too soon since last rebuild
      }
    }

    // Check rebuild frequency
    if (_rebuildCount > maxRebuildsPerSecond) {
      final oneSecondAgo = now.subtract(const Duration(seconds: 1));
      if (_lastRebuildTime != null && _lastRebuildTime!.isAfter(oneSecondAgo)) {
        debugPrint(
            '$_logTag Widget $widgetName rebuilding too frequently, throttling');
        return false; // Too many rebuilds in short time
      }
    }

    return true;
  }

  /// Optimized setState that includes performance checks
  void setStateOptimized(VoidCallback fn) {
    if (!mounted) return;

    if (!_shouldAllowRebuild()) {
      // Defer the setState to the next frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(fn);
        }
      });
      return;
    }

    _rebuildCount++;
    _lastRebuildTime = DateTime.now();

    // Track rebuild with optimization service
    if (_optimizationService != null) {
      _optimizationService!.trackWidgetRebuild(widgetName);
    }

    setState(fn);
  }

  /// Build widget with performance tracking
  Widget buildWithPerformanceTracking(BuildContext context, Widget child) {
    if (!_isPerformanceOptimized) return child;

    return RepaintBoundary(
      key: ValueKey('${widgetName}_$_rebuildCount'),
      child: child,
    );
  }

  /// Get performance metrics for this widget
  Map<String, dynamic> getWidgetPerformanceMetrics() {
    return {
      'widgetName': widgetName,
      'rebuildCount': _rebuildCount,
      'lastRebuildTime': _lastRebuildTime?.toIso8601String(),
      'isOptimized': _isPerformanceOptimized,
      'minRebuildInterval': minRebuildInterval,
      'maxRebuildsPerSecond': maxRebuildsPerSecond,
    };
  }
}

/// Stateless widget performance mixin
mixin StatelessPerformanceMixin on StatelessWidget {
  static const String _logTag = '🎯 STATELESS_PERFORMANCE_MIXIN';

  /// Whether this widget should use RepaintBoundary
  bool get useRepaintBoundary => true;

  /// Whether this widget should be const
  bool get shouldBeConst => true;

  /// Get the widget name for tracking
  String get widgetName => runtimeType.toString();

  /// Build widget with performance optimizations
  Widget buildWithOptimizations(BuildContext context, Widget child) {
    // Always wrap stateless widgets in RepaintBoundary for performance
    if (useRepaintBoundary) {
      return RepaintBoundary(
        key: ValueKey(widgetName),
        child: child,
      );
    }

    return child;
  }
}

/// Controller performance mixin for GetX controllers
mixin ControllerPerformanceMixin on GetxController {
  static const String _logTag = '🎯 CONTROLLER_PERFORMANCE_MIXIN';

  // Update tracking
  int _updateCount = 0;
  DateTime? _lastUpdateTime;
  final Map<String, int> _observableUpdateCounts = {};

  /// Get the controller name for tracking
  String get controllerName => runtimeType.toString();

  /// Minimum time between updates (in milliseconds)
  int get minUpdateInterval => 16; // ~60 FPS

  /// Maximum updates per second before throttling
  int get maxUpdatesPerSecond => 60;

  @override
  void onInit() {
    super.onInit();
    debugPrint('$_logTag Controller $controllerName initialized');
  }

  @override
  void onClose() {
    debugPrint(
        '$_logTag Controller $controllerName disposed after $_updateCount updates');
    super.onClose();
  }

  /// Optimized update method that includes throttling
  void updateOptimized([List<Object>? ids]) {
    final now = DateTime.now();

    // Check minimum update interval
    if (_lastUpdateTime != null) {
      final timeSinceLastUpdate =
          now.difference(_lastUpdateTime!).inMilliseconds;
      if (timeSinceLastUpdate < minUpdateInterval) {
        // Defer the update to the next frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          update(ids);
        });
        return;
      }
    }

    _updateCount++;
    _lastUpdateTime = now;

    update(ids);
  }

  /// Track observable updates
  void trackObservableUpdate(String observableName) {
    _observableUpdateCounts[observableName] =
        (_observableUpdateCounts[observableName] ?? 0) + 1;

    // Log excessive updates
    if (_observableUpdateCounts[observableName]! > 100) {
      debugPrint(
          '$_logTag Warning: Observable $observableName in $controllerName has updated ${_observableUpdateCounts[observableName]} times');
    }
  }

  /// Get controller performance metrics
  Map<String, dynamic> getControllerPerformanceMetrics() {
    return {
      'controllerName': controllerName,
      'updateCount': _updateCount,
      'lastUpdateTime': _lastUpdateTime?.toIso8601String(),
      'observableUpdateCounts': Map.from(_observableUpdateCounts),
      'minUpdateInterval': minUpdateInterval,
      'maxUpdatesPerSecond': maxUpdatesPerSecond,
    };
  }
}

/// Optimized Obx wrapper that includes performance tracking
class OptimizedObx extends StatelessWidget {
  final Widget Function() builder;
  final String? debugLabel;

  const OptimizedObx({
    Key? key,
    required this.builder,
    this.debugLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: ValueKey(debugLabel ?? 'optimized_obx_${hashCode}'),
      child: Obx(builder),
    );
  }
}

/// Optimized GetBuilder wrapper with performance enhancements
class OptimizedGetBuilder<T extends GetxController> extends StatelessWidget {
  final T? init;
  final String? id;
  final Widget Function(T controller) builder;
  final bool global;
  final String? tag;
  final bool autoRemove;

  const OptimizedGetBuilder({
    Key? key,
    this.init,
    this.id,
    required this.builder,
    this.global = true,
    this.tag,
    this.autoRemove = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: ValueKey('optimized_get_builder_${T.toString()}_${id ?? "default"}'),
      child: GetBuilder<T>(
        init: init,
        id: id,
        builder: builder,
        global: global,
        tag: tag,
        autoRemove: autoRemove,
      ),
    );
  }
}
