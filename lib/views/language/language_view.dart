import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/language/language_viewmodel.dart';
import '../../controllers/theme_service.dart';

class LanguageView extends StatefulWidget {
  const LanguageView({Key? key}) : super(key: key);

  @override
  State<LanguageView> createState() => _LanguageViewState();
}

class _LanguageViewState extends State<LanguageView> {
  final LanguageViewModel _viewModel = Get.put(LanguageViewModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'app_name'.tr,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'language_preference'.tr,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: ThemeService.onSurfaceColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'choose_your_language'.tr,
                style: TextStyle(
                  fontSize: 16,
                  color: ThemeService.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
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

                        return Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ThemeService.primaryColor.withOpacity(0.1)
                                : ThemeService.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? ThemeService.primaryColor
                                  : ThemeService.dividerColor,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? ThemeService.primaryColor
                                  : ThemeService.surfaceVariant,
                              radius: 20,
                              child: Text(
                                language.name.substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : ThemeService.onSurfaceVariant,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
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
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle,
                                    color: ThemeService.primaryColor,
                                    size: 24,
                                  )
                                : Icon(
                                    Icons.radio_button_unchecked,
                                    color: ThemeService.onSurfaceVariant,
                                    size: 24,
                                  ),
                            onTap: () =>
                                _viewModel.selectLanguageByModel(language),
                          ),
                        );
                      },
                    )),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeService.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  onPressed: () => _viewModel.onContinue(),
                  child: Text(
                    'continue'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
