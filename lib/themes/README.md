# ABTA App Theme System Documentation

## Overview

The ABTA app implements a comprehensive, robust light and dark mode theme system using Material 3 design principles. The system provides automatic theme switching, system theme detection, and consistent theming across all UI components.

## Architecture

### Core Components

1. **AppTheme** (`lib/themes/app_theme.dart`)
   - Central theme definitions
   - Material 3 color schemes
   - Comprehensive component themes
   - Both light and dark variants

2. **ThemeController** (`lib/controllers/theme_controller.dart`)
   - Reactive theme state management
   - Theme persistence with GetStorage
   - System theme detection
   - Theme switching logic

3. **ThemeService** (`lib/controllers/theme_service.dart`)
   - Static access to theme properties
   - Convenience methods for theme-aware styling
   - Quick color and text style access

4. **Theme Widgets** (`lib/widgets/theme_switch_widget.dart`)
   - Pre-built theme switching components
   - Themed UI components
   - Automatic theme adaptation

## Features

### ✅ Robust Theme Management
- **System Theme Detection**: Automatically follows device theme settings
- **Manual Override**: Users can manually select light or dark mode
- **Persistent Storage**: Theme preferences saved using GetStorage
- **Reactive Updates**: UI automatically updates when theme changes

### ✅ Material 3 Design
- **Modern Color System**: Uses Material 3 color schemes
- **Dynamic Colors**: Support for Material You color theming
- **Elevation Tinting**: Proper dark mode elevation handling
- **Accessibility**: High contrast and readability considerations

### ✅ Comprehensive Theming
- **All Components**: Every Material component properly themed
- **Custom Widgets**: Theme-aware custom components
- **Status Bar**: Proper status bar styling for both themes
- **Navigation**: Themed navigation and app bars

## Usage Guide

### Basic Theme Access

```dart
// Using ThemeService for static access
Container(
  color: ThemeService.surfaceColor,
  child: Text(
    'Hello World',
    style: ThemeService.titleMedium,
  ),
)

// Using Theme.of(context) for reactive access
Container(
  color: Theme.of(context).colorScheme.surface,
  child: Text(
    'Hello World',
    style: Theme.of(context).textTheme.titleMedium,
  ),
)
```

### Theme Control

```dart
// Get theme controller
final themeController = Get.find<ThemeController>();

// Toggle theme
await themeController.toggleTheme();

// Set specific theme
await themeController.setThemeMode(ThemeMode.dark);

// Follow system theme
await themeController.setFollowSystemTheme(true);

// Check current state
bool isDark = themeController.isDarkMode;
bool followsSystem = themeController.followSystemTheme;
```

### Theme Widgets

```dart
// Full theme selector with all options
ThemeSwitchWidget(
  showLabel: true,
  showSystemOption: true,
)

// Simple toggle switch
ThemeSwitchWidget(
  showSystemOption: false,
)

// Compact theme button for app bars
ThemeToggleButton()

// Themed card component
ThemedCard(
  child: Text('Content'),
  onTap: () => print('Tapped'),
)
```

### Color Usage

```dart
// Material 3 color scheme
Color primary = ThemeService.primaryColor;
Color surface = ThemeService.surfaceColor;
Color onSurface = ThemeService.onSurfaceColor;

// Status colors
Color success = ThemeService.successColor;
Color warning = ThemeService.warningColor;
Color error = ThemeService.errorColor;

// Brand colors
Color brandPrimary = ThemeService.brandPrimary;
Color brandAccent = ThemeService.brandAccent;

// Theme-aware colors
Color adaptiveColor = ThemeService.getThemedColor(
  lightColor: Colors.blue,
  darkColor: Colors.lightBlue,
);
```

### Text Styles

```dart
// Material 3 text styles
Text('Display Large', style: ThemeService.displayLarge);
Text('Headline Medium', style: ThemeService.headlineMedium);
Text('Title Large', style: ThemeService.titleLarge);
Text('Body Medium', style: ThemeService.bodyMedium);
Text('Label Small', style: ThemeService.labelSmall);

// Custom styled text
Text(
  'Custom Text',
  style: ThemeService.getThemedTextStyle(
    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  ),
);
```

## Implementation Details

### Color Schemes

#### Light Theme
- **Primary**: Blue (#2196F3)
- **Background**: White (#FFFFFF)
- **Surface**: White (#FFFFFF)
- **Error**: Red (#D32F2F)

#### Dark Theme
- **Primary**: Light Blue (#90CAF9)
- **Background**: Dark Grey (#121212)
- **Surface**: Dark Grey (#1E1E1E)
- **Error**: Light Red (#CF6679)

### Storage Keys
- `theme_mode`: Stores the selected theme mode index
- `follow_system_theme`: Boolean for system theme following

### Performance Optimizations
- **Cached Themes**: Theme data cached to avoid recreation
- **Efficient Updates**: Only rebuilds when theme actually changes
- **Static Access**: ThemeService provides non-reactive access for performance
- **Optimized Colors**: Pre-calculated color values for common use cases

## Best Practices

### 1. Use ThemeService for Static Access
```dart
// ✅ Good - Static access for performance
Container(color: ThemeService.surfaceColor)

// ❌ Avoid - Creates dependency on context
Container(color: Theme.of(context).colorScheme.surface)
```

### 2. Use GetBuilder for Theme-Reactive Widgets
```dart
// ✅ Good - Rebuilds only when theme changes
GetBuilder<ThemeController>(
  builder: (controller) => Container(
    color: controller.isDarkMode ? Colors.black : Colors.white,
  ),
)
```

### 3. Leverage Theme Widgets
```dart
// ✅ Good - Use provided themed components
ThemedCard(child: content)

// ❌ Avoid - Manual theme handling
Card(
  color: ThemeService.surfaceColor,
  child: content,
)
```

### 4. Consistent Color Usage
```dart
// ✅ Good - Use semantic color names
Color.primary = ThemeService.primaryColor;

// ❌ Avoid - Hardcoded colors
Color.blue = Colors.blue; // Won't adapt to theme
```

## Integration Examples

### Settings Screen
```dart
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        actions: [ThemeToggleButton()],
      ),
      body: Column(
        children: [
          ThemedCard(
            child: ThemeSwitchWidget(),
          ),
        ],
      ),
    );
  }
}
```

### Custom Themed Widget
```dart
class CustomWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) => Container(
        decoration: BoxDecoration(
          color: ThemeService.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ThemeService.outlineColor),
        ),
        child: Text(
          'Custom Content',
          style: ThemeService.bodyMedium,
        ),
      ),
    );
  }
}
```

## Troubleshooting

### Common Issues

1. **Theme not updating**: Ensure you're using `GetBuilder<ThemeController>` for reactive updates
2. **Wrong colors**: Use `ThemeService` colors instead of hardcoded values
3. **Storage errors**: Check that GetStorage is properly initialized in main()
4. **Status bar issues**: Use `ThemeService.systemOverlayStyle` for proper styling

### Debugging

```dart
// Check theme state
final controller = Get.find<ThemeController>();
print('Dark mode: ${controller.isDarkMode}');
print('Theme mode: ${controller.themeMode}');
print('Follow system: ${controller.followSystemTheme}');

// Check color values
print('Primary: ${ThemeService.primaryColor}');
print('Surface: ${ThemeService.surfaceColor}');
```

## Migration Guide

If upgrading from the old theme system:

1. Replace hardcoded `Color(0xFF...)` with `ThemeService.colorName`
2. Use `AppTheme.lightTheme`/`AppTheme.darkTheme` instead of custom ThemeData
3. Replace `SharedPreferences` theme storage with new `ThemeController`
4. Update widgets to use `GetBuilder<ThemeController>` for reactivity
5. Use provided theme widgets instead of custom implementations

## Contributing

When adding new components or colors:

1. Add colors to `AppColors` class in `app_theme.dart`
2. Update both light and dark theme definitions
3. Add convenience getters to `ThemeService`
4. Create theme-aware widget variants when needed
5. Update documentation and examples

## Recent Updates & Enhancements

### ✅ Accessibility Integration
- **Enhanced Widget Support**: Full integration with new accessibility widgets
- **Screen Reader Optimization**: Proper theme announcements for assistive technologies
- **High Contrast Support**: Enhanced contrast ratios for WCAG 2.1 AA compliance
- **Text Scaling**: Proper theme adaptation when system text size changes

### ✅ Simple UI Component Integration
- **BigSimpleButton Theming**: Automatic theme adaptation for large touch targets
- **SimpleInputField Styling**: Theme-aware form fields with proper contrast
- **SimpleActionCard Design**: Consistent theming across all action cards
- **Visual Feedback**: Theme-appropriate loading states and status indicators

### ✅ Smart Component Support
- **Dynamic Form Theming**: Theme adaptation for role-based form fields
- **Multi-Role Selector**: Consistent styling across role selection components
- **Search Filter Styling**: Theme-aware filter chips and search interfaces
- **Help System Theming**: Proper styling for contextual help components

### ✅ Performance Optimizations
- **Widget-Specific Caching**: Cached theme values for frequently used components
- **Efficient Rebuilds**: Smart rebuild strategies for complex widget trees
- **Memory Optimization**: Reduced memory footprint for theme-aware widgets
- **Startup Performance**: Faster theme initialization and application

## Future Enhancements

- [ ] Material You dynamic color support
- [ ] Advanced animation themes
- [ ] Custom color scheme creator
- [ ] Theme transitions and morphing
- [ ] Per-component theme overrides
- [ ] Seasonal theme variants 