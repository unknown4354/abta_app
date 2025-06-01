import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/theme_service.dart';
import '../../widgets/theme_toggle_widget.dart';

class ThemeDemoScreen extends StatelessWidget {
  const ThemeDemoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Demo'),
        actions: [
          ThemeToggleWidget(isCompact: true),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildQuickToggleSection(),
            const SizedBox(height: 24),
            _buildThemeModeSection(),
            const SizedBox(height: 24),
            _buildAutoThemeSection(),
            const SizedBox(height: 24),
            _buildColorShowcase(),
            const SizedBox(height: 24),
            _buildComponentShowcase(),
            const SizedBox(height: 24),
            _buildThemeInfoSection(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ThemeService.toggleTheme(),
        child: Obx(() => Icon(
              Get.find<ThemeController>().isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            )),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeService.primaryColor,
            ThemeService.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Robust Theme System',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ThemeService.onPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Experience seamless light and dark theme switching with advanced customization options.',
            style: TextStyle(
              fontSize: 16,
              color: ThemeService.onPrimaryColor.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickToggleSection() {
    return _buildSection(
      title: 'Quick Theme Toggle',
      child: Column(
        children: [
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ThemeToggleWidget(showLabel: true),
              ),
              const SizedBox(width: 16),
              ThemeToggleWidget(isCompact: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeModeSection() {
    return _buildSection(
      title: 'Theme Mode Selection',
      child: ThemeModeSelectorWidget(
        showDescription: true,
        padding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildAutoThemeSection() {
    return _buildSection(
      title: 'Auto Theme Schedule',
      child: AutoThemeScheduleWidget(
        padding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildColorShowcase() {
    return _buildSection(
      title: 'Color Palette',
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildColorRow('Primary', [
            ThemeService.primaryColor,
            ThemeService.onPrimaryColor,
            ThemeService.primaryContainer,
            ThemeService.onPrimaryContainer,
          ]),
          const SizedBox(height: 12),
          _buildColorRow('Secondary', [
            ThemeService.secondaryColor,
            ThemeService.onSecondaryColor,
            ThemeService.secondaryContainer,
            ThemeService.onSecondaryContainer,
          ]),
          const SizedBox(height: 12),
          _buildColorRow('Surface', [
            ThemeService.surfaceColor,
            ThemeService.onSurfaceColor,
            ThemeService.surfaceVariant,
            ThemeService.onSurfaceVariant,
          ]),
          const SizedBox(height: 12),
          _buildColorRow('Status', [
            ThemeService.errorColor,
            ThemeService.successColor,
            ThemeService.warningColor,
            ThemeService.infoColor,
          ]),
        ],
      ),
    );
  }

  Widget _buildColorRow(String label, List<Color> colors) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: ThemeService.onSurfaceColor,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: colors
                .map((color) => Expanded(
                      child: Container(
                        height: 40,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: ThemeService.outlineColor.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildComponentShowcase() {
    return _buildSection(
      title: 'Component Showcase',
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Elevated'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Outlined'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Text'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Cards
          Card(
            child: ListTile(
              leading: Icon(
                Icons.palette,
                color: ThemeService.primaryColor,
              ),
              title: Text(
                'Themed Card',
                style: TextStyle(color: ThemeService.onSurfaceColor),
              ),
              subtitle: Text(
                'This card adapts to the current theme',
                style: TextStyle(color: ThemeService.onSurfaceVariant),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeColor: ThemeService.primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Text Field
          TextField(
            decoration: const InputDecoration(
              labelText: 'Themed Text Field',
              hintText: 'Enter some text...',
              prefixIcon: Icon(Icons.edit),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeInfoSection() {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return _buildSection(
          title: 'Theme Information',
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildInfoRow('Current Mode', controller.currentThemeDescription),
              _buildInfoRow(
                  'Dark Mode', controller.isDarkMode ? 'Enabled' : 'Disabled'),
              _buildInfoRow(
                  'Follow System', controller.followSystemTheme ? 'Yes' : 'No'),
              _buildInfoRow(
                  'System Dark', controller.isSystemDarkMode ? 'Yes' : 'No'),
              _buildInfoRow('Transitions',
                  controller.themeTransitionEnabled ? 'Enabled' : 'Disabled'),
              if (controller.appThemeMode == AppThemeMode.auto) ...[
                _buildInfoRow(
                    'Dark Starts', _formatTime(controller.autoThemeStartTime)),
                _buildInfoRow(
                    'Light Starts', _formatTime(controller.autoThemeEndTime)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: ThemeService.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: ThemeService.onSurfaceColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.onSurfaceColor,
              ),
            ),
          ),
          child,
          const SizedBox(height: 16),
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
