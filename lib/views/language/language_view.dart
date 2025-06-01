import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/language/language_viewmodel.dart';

class LanguageView extends StatefulWidget {
  const LanguageView({Key? key}) : super(key: key);

  @override
  State<LanguageView> createState() => _LanguageViewState();
}

class _LanguageViewState extends State<LanguageView> {
  final LanguageViewModel _viewModel = Get.put(LanguageViewModel());

  @override
  Widget build(BuildContext context) {
    // Use theme directly from context
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'ABTA',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Language Preference',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Obx(() => ListView(
                  children: _viewModel.languages.map((lang) {
                    return RadioListTile<String>(
                      title: Text(
                        lang,
                        style: TextStyle(color: textColor),
                      ),
                      value: lang,
                      groupValue: _viewModel.selectedLanguage.value,
                      onChanged: (value) {
                        _viewModel.selectLanguage(value!);
                      },
                      activeColor: primaryColor,
                    );
                  }).toList(),
                )),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _viewModel.onContinue(),
                  child: const Text(
                    'CONTINUE',
                    style: TextStyle(fontSize: 18, color: Colors.white),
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
