import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/theme_service.dart';
import '../../widgets/theme_widgets.dart';

class ThemeDemoView extends StatelessWidget {
  const ThemeDemoView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Theme System Demo',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: ThemeService.appBarColor,
        elevation: 0,
        actions: [
          const ThemeToggleWidget(),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Theme Status
              Row(
                children: [
                  const ThemeStatusWidget(),
                  const Spacer(),
                  GetBuilder<ThemeController>(
                    builder: (controller) {
                      return Obx(() => Text(
                            controller.currentThemeDescription,
                            style: TextStyle(
                              color: ThemeService.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Theme Mode Selector
              const ThemeModeSelectorWidget(),
              const SizedBox(height: 16),

              // Auto Theme Schedule (only shows when auto mode is selected)
              const AutoThemeScheduleWidget(),
              const SizedBox(height: 16),

              // Theme Transition Toggle
              const ThemeTransitionToggleWidget(),
              const SizedBox(height: 24),

              // Color Palette Demo
              _buildColorPaletteSection(),
              const SizedBox(height: 24),

              // Component Showcase
              _buildComponentShowcase(),
              const SizedBox(height: 24),

              // Theme Information
              _buildThemeInfoSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorPaletteSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Color Palette',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 16),

          // Primary Colors
          _buildColorSection('Primary Colors', [
            _buildColorItem('Primary', ThemeService.primaryColor,
                ThemeService.onPrimaryColor),
            _buildColorItem('Primary Container', ThemeService.primaryContainer,
                ThemeService.onPrimaryContainer),
          ]),

          // Secondary Colors
          _buildColorSection('Secondary Colors', [
            _buildColorItem('Secondary', ThemeService.secondaryColor,
                ThemeService.onSecondaryColor),
            _buildColorItem(
                'Secondary Container',
                ThemeService.secondaryContainer,
                ThemeService.onSecondaryContainer),
          ]),

          // Surface Colors
          _buildColorSection('Surface Colors', [
            _buildColorItem('Surface', ThemeService.surfaceColor,
                ThemeService.onSurfaceColor),
            _buildColorItem('Surface Variant', ThemeService.surfaceVariant,
                ThemeService.onSurfaceVariant),
            _buildColorItem('Background', ThemeService.backgroundColor,
                ThemeService.onBackgroundColor),
          ]),

          // Status Colors
          _buildColorSection('Status Colors', [
            _buildColorItem(
                'Error', ThemeService.errorColor, ThemeService.onErrorColor),
            _buildColorItem('Success', ThemeService.successColor, Colors.white),
            _buildColorItem('Warning', ThemeService.warningColor, Colors.white),
          ]),
        ],
      ),
    );
  }

  Widget _buildColorSection(String title, List<Widget> colorItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ThemeService.onSurfaceColor,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: colorItems,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildColorItem(String name, Color color, Color onColor) {
    return Container(
      width: 100,
      height: 80,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.palette,
            color: onColor,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: TextStyle(
              color: onColor,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComponentShowcase() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Component Showcase',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 16),

          // Buttons
          Text(
            'Buttons',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: () {},
                child: const Text('Elevated'),
              ),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Outlined'),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('Text'),
              ),
              FilledButton(
                onPressed: () {},
                child: const Text('Filled'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Cards
          Text(
            'Cards',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite,
                          color: ThemeService.primaryColor,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Standard Card',
                          style: TextStyle(
                            color: ThemeService.onSurfaceColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.star,
                          color: ThemeService.secondaryColor,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Elevated Card',
                          style: TextStyle(
                            color: ThemeService.onSurfaceColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Form Elements
          Text(
            'Form Elements',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ThemeService.onSurfaceColor,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Text Field',
              hintText: 'Enter some text',
              border: OutlineInputBorder(),
            ),
            style: TextStyle(color: ThemeService.onSurfaceColor),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: const Text('Checkbox'),
                  value: true,
                  onChanged: (value) {},
                  activeColor: ThemeService.primaryColor,
                ),
              ),
              Expanded(
                child: SwitchListTile(
                  title: const Text('Switch'),
                  value: true,
                  onChanged: (value) {},
                  activeColor: ThemeService.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeInfoSection() {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Theme Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ThemeService.onSurfaceColor,
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => _buildInfoRow(
                  'Current Mode', controller.isDarkMode ? 'Dark' : 'Light')),
              _buildInfoRow(
                  'Theme Mode', controller.appThemeMode.name.toUpperCase()),
              Obx(() => _buildInfoRow('Follow System',
                  controller.followSystemTheme ? 'Yes' : 'No')),
              Obx(() => _buildInfoRow('System Dark Mode',
                  controller.isSystemDarkMode ? 'Yes' : 'No')),
              Obx(() => _buildInfoRow('Transitions Enabled',
                  controller.themeTransitionEnabled ? 'Yes' : 'No')),
              if (controller.appThemeMode == AppThemeMode.auto) ...[
                Obx(() => _buildInfoRow('Dark Theme Start',
                    _formatTime(controller.autoThemeStartTime))),
                Obx(() => _buildInfoRow('Light Theme Start',
                    _formatTime(controller.autoThemeEndTime))),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: ThemeService.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: ThemeService.onSurfaceColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
