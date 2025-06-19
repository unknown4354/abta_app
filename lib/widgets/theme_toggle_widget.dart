import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/theme_service.dart';

class ThemeToggleWidget extends StatelessWidget {
  final bool showLabel;
  final bool isCompact;
  final Color? activeColor;
  final Color? inactiveColor;

  const ThemeToggleWidget({
    Key? key,
    this.showLabel = true,
    this.isCompact = false,
    this.activeColor,
    this.inactiveColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      id: 'theme_toggle', // Specific ID to prevent unnecessary rebuilds
      builder: (themeController) {
        if (isCompact) {
          return _buildCompactToggle(themeController);
        } else {
          return _buildFullToggle(themeController);
        }
      },
    );
  }

  Widget _buildCompactToggle(ThemeController themeController) {
    return Obx(() => IconButton(
          icon: Icon(
            themeController.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            color: activeColor ?? ThemeService.primaryColor,
          ),
          onPressed: () => themeController.toggleTheme(),
          tooltip: themeController.isDarkMode
              ? 'Switch to light theme'
              : 'Switch to dark theme',
        ));
  }

  Widget _buildFullToggle(ThemeController themeController) {
    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.light_mode,
                color: !themeController.isDarkMode
                    ? (activeColor ?? ThemeService.primaryColor)
                    : (inactiveColor ?? ThemeService.onSurfaceVariant),
                size: 20,
              ),
              const SizedBox(width: 8),
              Switch(
                value: themeController.isDarkMode,
                onChanged: (_) => themeController.toggleTheme(),
                activeColor: activeColor ?? ThemeService.primaryColor,
                inactiveThumbColor:
                    inactiveColor ?? ThemeService.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.dark_mode,
                color: themeController.isDarkMode
                    ? (activeColor ?? ThemeService.primaryColor)
                    : (inactiveColor ?? ThemeService.onSurfaceVariant),
                size: 20,
              ),
              if (showLabel) ...[
                const SizedBox(width: 12),
                Text(
                  themeController.isDarkMode ? 'Dark' : 'Light',
                  style: TextStyle(
                    color: ThemeService.onSurfaceColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ));
  }
}

class ThemeModeSelectorWidget extends StatelessWidget {
  final bool showDescription;
  final EdgeInsets? padding;

  const ThemeModeSelectorWidget({
    Key? key,
    this.showDescription = true,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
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
                    Icons.palette_outlined,
                    color: ThemeService.primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Theme Mode',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ThemeService.onSurfaceColor,
                    ),
                  ),
                ],
              ),
              if (showDescription) ...[
                const SizedBox(height: 8),
                Obx(() => Text(
                      themeController.currentThemeDescription,
                      style: TextStyle(
                        fontSize: 13,
                        color: ThemeService.onSurfaceVariant,
                      ),
                    )),
              ],
              const SizedBox(height: 16),
              ...themeController.themeOptions.map((option) {
                return Obx(() {
                  final isSelected =
                      themeController.appThemeMode == option['mode'];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () =>
                          themeController.setAppThemeMode(option['mode']),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ThemeService.primaryColor.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? ThemeService.primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              option['icon'],
                              color: isSelected
                                  ? ThemeService.primaryColor
                                  : ThemeService.onSurfaceVariant,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option['title'],
                                    style: TextStyle(
                                      color: isSelected
                                          ? ThemeService.primaryColor
                                          : ThemeService.onSurfaceColor,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    option['subtitle'],
                                    style: TextStyle(
                                      color: ThemeService.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: ThemeService.primaryColor,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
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

class AutoThemeScheduleWidget extends StatelessWidget {
  final EdgeInsets? padding;

  const AutoThemeScheduleWidget({
    Key? key,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return Obx(() {
          if (themeController.appThemeMode != AppThemeMode.auto) {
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeSelector(
                        context,
                        'Dark theme starts',
                        Icons.dark_mode,
                        themeController.autoThemeStartTime,
                        (time) => themeController.setAutoThemeTimes(
                          startTime: time,
                          endTime: themeController.autoThemeEndTime,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTimeSelector(
                        context,
                        'Light theme starts',
                        Icons.light_mode,
                        themeController.autoThemeEndTime,
                        (time) => themeController.setAutoThemeTimes(
                          startTime: themeController.autoThemeStartTime,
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

  Widget _buildTimeSelector(
    BuildContext context,
    String label,
    IconData icon,
    TimeOfDay time,
    Function(TimeOfDay) onTimeSelected,
  ) {
    return InkWell(
      onTap: () => _showTimePicker(context, time, onTimeSelected, label),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ThemeService.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ThemeService.dividerColor),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: ThemeService.onSurfaceVariant,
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
