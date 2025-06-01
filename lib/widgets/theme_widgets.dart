import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/theme_service.dart';

/// A compact theme toggle widget that can be used in app bars or other compact spaces
class ThemeToggleWidget extends StatelessWidget {
  final bool showLabel;
  final double iconSize;
  final EdgeInsets? padding;

  const ThemeToggleWidget({
    Key? key,
    this.showLabel = false,
    this.iconSize = 24.0,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Obx(() {
          final isDark = controller.isDarkMode;
          final icon = isDark ? Icons.light_mode : Icons.dark_mode;
          final label = isDark ? 'Light' : 'Dark';

          if (showLabel) {
            return Padding(
              padding: padding ?? const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () => controller.toggleTheme(),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon,
                          size: iconSize, color: ThemeService.primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          color: ThemeService.onSurfaceColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Padding(
            padding: padding ?? const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () => controller.toggleTheme(),
              icon: Icon(icon, size: iconSize),
              color: ThemeService.primaryColor,
              tooltip: 'Switch to $label theme',
            ),
          );
        });
      },
    );
  }
}

/// A full theme mode selector widget with all available options
class ThemeModeSelectorWidget extends StatelessWidget {
  final bool showTitle;
  final String? title;
  final EdgeInsets? padding;

  const ThemeModeSelectorWidget({
    Key? key,
    this.showTitle = true,
    this.title,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showTitle) ...[
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      color: ThemeService.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      title ?? 'Theme Mode',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ThemeService.onSurfaceColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              ...controller.themeOptions.map((option) {
                return Obx(() {
                  final isSelected = controller.appThemeMode == option['mode'];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ThemeService.primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? ThemeService.primaryColor
                            : ThemeService.dividerColor,
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        option['icon'],
                        color: isSelected
                            ? ThemeService.primaryColor
                            : ThemeService.onSurfaceVariant,
                      ),
                      title: Text(
                        option['title'],
                        style: TextStyle(
                          color: isSelected
                              ? ThemeService.primaryColor
                              : ThemeService.onSurfaceColor,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        option['subtitle'],
                        style: TextStyle(
                          color: ThemeService.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle,
                              color: ThemeService.primaryColor,
                            )
                          : null,
                      onTap: () {
                        controller.setAppThemeMode(option['mode']);
                      },
                    ),
                  );
                });
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

/// Widget for configuring auto theme schedule
class AutoThemeScheduleWidget extends StatelessWidget {
  final EdgeInsets? padding;

  const AutoThemeScheduleWidget({
    Key? key,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Obx(() {
          if (controller.appThemeMode != AppThemeMode.auto) {
            return const SizedBox.shrink();
          }

          return Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ThemeService.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ThemeService.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      color: ThemeService.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Auto Theme Schedule',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeService.onSurfaceColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Set when dark theme should be active',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeCard(
                        context,
                        controller,
                        'Dark theme starts',
                        controller.autoThemeStartTime,
                        Icons.dark_mode,
                        (time) => controller.setAutoThemeTimes(
                          startTime: time,
                          endTime: controller.autoThemeEndTime,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTimeCard(
                        context,
                        controller,
                        'Light theme starts',
                        controller.autoThemeEndTime,
                        Icons.light_mode,
                        (time) => controller.setAutoThemeTimes(
                          startTime: controller.autoThemeStartTime,
                          endTime: time,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Widget _buildTimeCard(
    BuildContext context,
    ThemeController controller,
    String label,
    TimeOfDay time,
    IconData icon,
    Function(TimeOfDay) onTimeChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeService.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: InkWell(
        onTap: () => _showTimePicker(context, time, onTimeChanged, label),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(
                icon,
                color: ThemeService.primaryColor,
                size: 20,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: ThemeService.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _formatTime(time),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ThemeService.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showTimePicker(
    BuildContext context,
    TimeOfDay initialTime,
    Function(TimeOfDay) onTimeSelected,
    String title,
  ) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: title,
      builder: (context, child) {
        return Theme(
          data: ThemeService.currentTheme,
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      onTimeSelected(pickedTime);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

/// A theme status indicator widget
class ThemeStatusWidget extends StatelessWidget {
  final bool showIcon;
  final bool showDescription;
  final EdgeInsets? padding;

  const ThemeStatusWidget({
    Key? key,
    this.showIcon = true,
    this.showDescription = true,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Obx(() {
          final isDark = controller.isDarkMode;
          final icon = isDark ? Icons.dark_mode : Icons.light_mode;
          final status = isDark ? 'Dark' : 'Light';

          return Container(
            padding: padding ??
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ThemeService.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: ThemeService.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showIcon) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: ThemeService.primaryColor,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  showDescription ? '$status Theme' : status,
                  style: TextStyle(
                    color: ThemeService.primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }
}

/// A theme transition toggle widget
class ThemeTransitionToggleWidget extends StatelessWidget {
  final EdgeInsets? padding;

  const ThemeTransitionToggleWidget({
    Key? key,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => Row(
                children: [
                  Icon(
                    Icons.animation,
                    color: ThemeService.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smooth Transitions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ThemeService.onSurfaceColor,
                          ),
                        ),
                        Text(
                          'Animate theme changes',
                          style: TextStyle(
                            fontSize: 13,
                            color: ThemeService.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: controller.themeTransitionEnabled,
                    onChanged: controller.setThemeTransitionEnabled,
                    activeColor: ThemeService.primaryColor,
                  ),
                ],
              )),
        );
      },
    );
  }
}

/// A comprehensive theme demo widget showing current theme colors
class ThemeDemoWidget extends StatelessWidget {
  final EdgeInsets? padding;

  const ThemeDemoWidget({
    Key? key,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Preview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildColorRow('Primary', ThemeService.primaryColor,
              ThemeService.onPrimaryColor),
          _buildColorRow('Secondary', ThemeService.secondaryColor,
              ThemeService.onSecondaryColor),
          _buildColorRow('Surface', ThemeService.surfaceColor,
              ThemeService.onSurfaceColor),
          _buildColorRow('Background', ThemeService.backgroundColor,
              ThemeService.onBackgroundColor),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Primary Button'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Outlined Button'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorRow(String label, Color color, Color onColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ThemeService.dividerColor),
            ),
            child: Icon(
              Icons.palette,
              color: onColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                Text(
                  color.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
