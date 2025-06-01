import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/theme_service.dart';
import '../widgets/theme_switch_widget.dart';

/// Demo screen showcasing the robust theme system features
class ThemeDemoScreen extends StatelessWidget {
  const ThemeDemoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Theme System Demo',
          style: ThemeService.titleLarge,
        ),
        actions: [
          ThemeToggleButton(),
          const SizedBox(width: 8),
        ],
        systemOverlayStyle: ThemeService.systemOverlayStyle,
      ),
      body: GetBuilder<ThemeController>(
        builder: (controller) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Theme Status Card
                _buildStatusCard(controller),
                const SizedBox(height: 16),

                // Theme Controls
                _buildThemeControls(),
                const SizedBox(height: 16),

                // Color Showcase
                _buildColorShowcase(),
                const SizedBox(height: 16),

                // Typography Showcase
                _buildTypographyShowcase(),
                const SizedBox(height: 16),

                // Component Showcase
                _buildComponentShowcase(),
                const SizedBox(height: 16),

                // Custom Themed Widgets
                _buildCustomWidgets(),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ThemeService.toggleTheme();
        },
        child: GetBuilder<ThemeController>(
          builder: (controller) => Icon(
            controller.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(ThemeController controller) {
    return ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Theme Status',
            style: ThemeService.headlineSmall,
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Theme Mode', controller.themeMode.name),
          _buildInfoRow('Dark Mode', controller.isDarkMode ? 'Yes' : 'No'),
          _buildInfoRow(
              'Follow System', controller.followSystemTheme ? 'Yes' : 'No'),
          _buildInfoRow(
              'Platform Brightness',
              WidgetsBinding
                  .instance.platformDispatcher.platformBrightness.name),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: ThemeService.bodyMedium),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: ThemeService.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: ThemeService.labelMedium.copyWith(
                color: ThemeService.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeControls() {
    return ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Controls',
            style: ThemeService.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Full theme selector
          const ThemeSwitchWidget(),

          const Divider(),

          // Simple toggle
          const ThemeSwitchWidget(
            showSystemOption: false,
            showLabel: true,
          ),

          const Divider(),

          // Compact switches
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const ThemeSwitchWidget(compact: true),
              ThemeToggleButton(
                iconSize: 32,
                iconColor: ThemeService.primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorShowcase() {
    return ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Color Palette',
            style: ThemeService.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Primary colors
          _buildColorSection('Primary Colors', [
            ('Primary', ThemeService.primaryColor, ThemeService.onPrimaryColor),
            (
              'Primary Container',
              ThemeService.primaryContainer,
              ThemeService.onPrimaryContainer
            ),
            (
              'Secondary',
              ThemeService.secondaryColor,
              ThemeService.onSecondaryColor
            ),
            (
              'Tertiary',
              ThemeService.tertiaryColor,
              ThemeService.onTertiaryColor
            ),
          ]),

          const SizedBox(height: 16),

          // Surface colors
          _buildColorSection('Surface Colors', [
            (
              'Background',
              ThemeService.backgroundColor,
              ThemeService.onBackgroundColor
            ),
            ('Surface', ThemeService.surfaceColor, ThemeService.onSurfaceColor),
            (
              'Surface Variant',
              ThemeService.surfaceVariant,
              ThemeService.onSurfaceVariant
            ),
            ('Outline', ThemeService.outlineColor, ThemeService.surfaceColor),
          ]),

          const SizedBox(height: 16),

          // Status colors
          _buildColorSection('Status Colors', [
            ('Success', ThemeService.successColor, Colors.white),
            ('Warning', ThemeService.warningColor, Colors.white),
            ('Error', ThemeService.errorColor, ThemeService.onErrorColor),
            ('Info', ThemeService.infoColor, Colors.white),
          ]),
        ],
      ),
    );
  }

  Widget _buildColorSection(String title, List<(String, Color, Color)> colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: ThemeService.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: colors.map((colorInfo) {
            final (name, color, onColor) = colorInfo;
            return Container(
              width: 80,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ThemeService.outlineVariant),
              ),
              child: Center(
                child: Text(
                  name,
                  style: ThemeService.labelSmall.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTypographyShowcase() {
    return ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Typography Scale',
            style: ThemeService.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildTextExample('Display Large', ThemeService.displayLarge),
          _buildTextExample('Display Medium', ThemeService.displayMedium),
          _buildTextExample('Headline Large', ThemeService.headlineLarge),
          _buildTextExample('Headline Medium', ThemeService.headlineMedium),
          _buildTextExample('Title Large', ThemeService.titleLarge),
          _buildTextExample('Title Medium', ThemeService.titleMedium),
          _buildTextExample('Body Large', ThemeService.bodyLarge),
          _buildTextExample('Body Medium', ThemeService.bodyMedium),
          _buildTextExample('Label Large', ThemeService.labelLarge),
          _buildTextExample('Label Medium', ThemeService.labelMedium),
        ],
      ),
    );
  }

  Widget _buildTextExample(String name, TextStyle style) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              name,
              style: ThemeService.labelSmall.copyWith(
                color: ThemeService.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Sample Text',
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentShowcase() {
    return ThemedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Material Components',
            style: ThemeService.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Buttons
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
            ],
          ),

          const SizedBox(height: 16),

          // Form fields
          TextField(
            decoration: const InputDecoration(
              labelText: 'Input Field',
              hintText: 'Enter text here',
            ),
          ),

          const SizedBox(height: 16),

          // Switches and toggles
          Row(
            children: [
              Switch(
                value: true,
                onChanged: (_) {},
              ),
              const SizedBox(width: 16),
              Checkbox(
                value: true,
                onChanged: (_) {},
              ),
              const SizedBox(width: 16),
              Radio<bool>(
                value: true,
                groupValue: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomWidgets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Custom Themed Widgets',
          style: ThemeService.headlineSmall,
        ),
        const SizedBox(height: 16),

        // Themed container
        ThemedContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'ThemedContainer',
                style: ThemeService.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'This container automatically adapts to the current theme with proper colors and borders.',
                style: ThemeService.bodyMedium,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Multiple themed cards
        Row(
          children: [
            Expanded(
              child: ThemedCard(
                elevation: 2,
                child: Column(
                  children: [
                    Icon(
                      Icons.light_mode,
                      size: 32,
                      color: ThemeService.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Light Theme',
                      style: ThemeService.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ThemedCard(
                elevation: 2,
                child: Column(
                  children: [
                    Icon(
                      Icons.dark_mode,
                      size: 32,
                      color: ThemeService.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Dark Theme',
                      style: ThemeService.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
