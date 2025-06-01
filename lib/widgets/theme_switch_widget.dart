import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/theme_service.dart';

/// A customizable theme switch widget that allows users to toggle between
/// light, dark, and system theme modes
class ThemeSwitchWidget extends StatelessWidget {
  final bool showLabel;
  final bool showSystemOption;
  final EdgeInsets? padding;
  final bool compact;

  const ThemeSwitchWidget({
    Key? key,
    this.showLabel = true,
    this.showSystemOption = true,
    this.padding,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        if (compact) {
          return _buildCompactSwitch(controller);
        } else if (showSystemOption) {
          return _buildSegmentedControl(controller);
        } else {
          return _buildToggleSwitch(controller);
        }
      },
    );
  }

  Widget _buildCompactSwitch(ThemeController controller) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(8.0),
      child: IconButton(
        onPressed: controller.toggleTheme,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return RotationTransition(
              turns: animation,
              child: child,
            );
          },
          child: Icon(
            controller.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            key: ValueKey(controller.isDarkMode),
            color: ThemeService.primaryColor,
          ),
        ),
        tooltip: controller.isDarkMode
            ? 'Switch to Light Mode'
            : 'Switch to Dark Mode',
      ),
    );
  }

  Widget _buildToggleSwitch(ThemeController controller) {
    return Padding(
      padding: padding ??
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          if (showLabel) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dark Mode',
                    style: ThemeService.titleMedium,
                  ),
                  Text(
                    controller.isDarkMode
                        ? 'Dark theme active'
                        : 'Light theme active',
                    style: ThemeService.bodySmall.copyWith(
                      color: ThemeService.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
          ],
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Switch.adaptive(
              value: controller.isDarkMode,
              onChanged: (_) => controller.toggleTheme(),
              activeColor: ThemeService.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl(ThemeController controller) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLabel) ...[
            Text(
              'Theme Mode',
              style: ThemeService.titleMedium,
            ),
            const SizedBox(height: 12),
          ],
          Container(
            decoration: BoxDecoration(
              color: ThemeService.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildThemeOption(
                    controller: controller,
                    mode: ThemeMode.light,
                    icon: Icons.light_mode,
                    label: 'Light',
                    isSelected:
                        !controller.followSystemTheme && !controller.isDarkMode,
                  ),
                ),
                Expanded(
                  child: _buildThemeOption(
                    controller: controller,
                    mode: ThemeMode.dark,
                    icon: Icons.dark_mode,
                    label: 'Dark',
                    isSelected:
                        !controller.followSystemTheme && controller.isDarkMode,
                  ),
                ),
                Expanded(
                  child: _buildThemeOption(
                    controller: controller,
                    mode: ThemeMode.system,
                    icon: Icons.settings_suggest,
                    label: 'System',
                    isSelected: controller.followSystemTheme,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required ThemeController controller,
    required ThemeMode mode,
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => controller.setThemeMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? ThemeService.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ThemeService.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                key: ValueKey('${mode}_$isSelected'),
                color: isSelected
                    ? ThemeService.onPrimaryColor
                    : ThemeService.onSurfaceVariant,
                size: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: ThemeService.labelSmall.copyWith(
                color: isSelected
                    ? ThemeService.onPrimaryColor
                    : ThemeService.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A simple theme toggle button that can be used in app bars
class ThemeToggleButton extends StatelessWidget {
  final double? iconSize;
  final Color? iconColor;
  final String? tooltip;

  const ThemeToggleButton({
    Key? key,
    this.iconSize,
    this.iconColor,
    this.tooltip,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return IconButton(
          onPressed: controller.toggleTheme,
          iconSize: iconSize ?? 24,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: child,
              );
            },
            child: Icon(
              controller.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              key: ValueKey(controller.isDarkMode),
              color: iconColor ?? ThemeService.onSurfaceColor,
            ),
          ),
          tooltip: tooltip ??
              (controller.isDarkMode
                  ? 'Switch to Light Mode'
                  : 'Switch to Dark Mode'),
        );
      },
    );
  }
}

/// A themed card widget that automatically adapts to the current theme
class ThemedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? elevation;
  final BorderRadius? borderRadius;
  final Color? color;
  final VoidCallback? onTap;

  const ThemedCard({
    Key? key,
    required this.child,
    this.padding,
    this.elevation,
    this.borderRadius,
    this.color,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation ?? 1,
      color: color ?? ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// A themed container that responds to theme changes
class ThemedContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const ThemedContainer({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.boxShadow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? ThemeService.surfaceColor,
        borderRadius: borderRadius ?? BorderRadius.circular(8),
        border: border ??
            Border.all(
              color: ThemeService.outlineVariant,
              width: 1,
            ),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
