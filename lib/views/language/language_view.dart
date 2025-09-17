import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/language/language_viewmodel.dart';
import '../../controllers/theme_service.dart';

class LanguageView extends StatefulWidget {
  final bool isFirstTimeSelection;

  const LanguageView({
    Key? key,
    this.isFirstTimeSelection = false,
  }) : super(key: key);

  @override
  State<LanguageView> createState() => _LanguageViewState();
}

class _LanguageViewState extends State<LanguageView>
    with TickerProviderStateMixin {
  late final LanguageViewModel _viewModel;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize viewmodel with first-time selection parameter
    _viewModel = Get.put(LanguageViewModel());
    _viewModel.setFirstTimeSelection(widget.isFirstTimeSelection);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // App Logo and Welcome Header
                  Center(
                    child: Column(
                      children: [
                        // App Logo
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: ThemeService.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.local_shipping,
                            size: 32,
                            color: ThemeService.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // App Name
                        Text(
                          'ABTA',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: ThemeService.primaryColor,
                          ),
                        ),

                        // First-time welcome message or regular subtitle
                        Obx(() => _viewModel.isFirstTimeSelection.value
                            ? Column(
                                children: [
                                  const SizedBox(height: 6),
                                  Text(
                                    'Welcome to ABTA',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: ThemeService.onSurfaceColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink()),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Dynamic header based on context
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _viewModel.getWelcomeMessage(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: ThemeService.onSurfaceColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _viewModel.getSubtitleMessage(),
                            style: TextStyle(
                              fontSize: 15,
                              color: ThemeService.onSurfaceVariant,
                            ),
                          ),

                          // Additional helpful text for first-time users
                          Obx(() {
                            if (_viewModel.isFirstTimeSelection.value) {
                              return Column(
                                children: [
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: ThemeService.primaryColor
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: ThemeService.primaryColor
                                            .withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: ThemeService.primaryColor,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Language can be changed later from settings',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: ThemeService.primaryColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              return const SizedBox.shrink();
                            }
                          }),
                        ],
                      )),

                  const SizedBox(height: 24),

                  // Language List
                  Expanded(
                    child: Obx(() => ListView.separated(
                          itemCount: _viewModel.languages.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final language = _viewModel.languages[index];
                            final isSelected =
                                _viewModel.selectedLanguageCode.value ==
                                    language.code;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? ThemeService.primaryColor.withOpacity(0.1)
                                    : ThemeService.cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? ThemeService.primaryColor
                                      : ThemeService.dividerColor,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: ThemeService.primaryColor
                                              .withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? ThemeService.primaryColor
                                        : ThemeService.surfaceVariant,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      language.name
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : ThemeService.onSurfaceVariant,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  language.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? ThemeService.primaryColor
                                        : ThemeService.onSurfaceColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Text(
                                  language.nativeName,
                                  style: TextStyle(
                                    color: ThemeService.onSurfaceVariant,
                                    fontSize: 14,
                                  ),
                                ),
                                trailing: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check_circle,
                                          color: ThemeService.primaryColor,
                                          size: 24,
                                          key: const ValueKey('selected'),
                                        )
                                      : Icon(
                                          Icons.radio_button_unchecked,
                                          color: ThemeService.onSurfaceVariant,
                                          size: 24,
                                          key: const ValueKey('unselected'),
                                        ),
                                ),
                                onTap: () =>
                                    _viewModel.selectLanguageByModel(language),
                              ),
                            );
                          },
                        )),
                  ),

                  // Bottom padding - responsive
                  SizedBox(height: MediaQuery.of(context).size.height * 0.02),

                  // Continue Button - Safe area aware
                  SafeArea(
                    child: Obx(() => SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ThemeService.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 3,
                              shadowColor:
                                  ThemeService.primaryColor.withOpacity(0.3),
                            ),
                            onPressed:
                                _viewModel.selectedLanguageCode.value.isNotEmpty
                                    ? () => _viewModel.onContinue()
                                    : null,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _viewModel.getContinueButtonText(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, size: 20),
                              ],
                            ),
                          ),
                        )),
                  ),

                  // Bottom safe area padding
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
