import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/navigation_utils.dart';

class HelpView extends StatelessWidget {
  const HelpView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);

    // Debug: Print translation test
    debugPrint('=== TRANSLATION DEBUG ===');
    debugPrint('help_support translation: Help & Support');
    debugPrint('Current locale: ${Get.locale}');
    debugPrint('Fallback locale: ${Get.fallbackLocale}');
    debugPrint('========================');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          // Temporary fallback for testing
          Get.locale?.languageCode == 'hi'
              ? 'सहायता और समर्थन'
              : 'Help & Support',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => NavigationUtils.pop(context),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Debug translation widget
              if (Get.locale?.languageCode == 'hi')
                Container(
                  padding: EdgeInsets.all(8),
                  margin: EdgeInsets.only(bottom: 16),
                  color: Colors.blue.withOpacity(0.1),
                  child: Text(
                    'Debug: Locale is Hindi. Translation test: Help & Support',
                    style: TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ),

              _buildSection(
                context,
                Get.locale?.languageCode == 'hi'
                    ? 'अक्सर पूछे जाने वाले प्रश्न'
                    : 'Frequently Asked Questions',
                [
                  _buildFAQItem(
                    context,
                    Get.locale?.languageCode == 'hi'
                        ? 'मैं अपनी प्रोफाइल कैसे अपडेट करूं?'
                        : 'How do I update my profile?',
                    Get.locale?.languageCode == 'hi'
                        ? 'अपनी प्रोफाइल अपडेट करने के लिए, प्रोफाइल टैब पर जाएं और "प्रोफाइल संपादित करें" पर टैप करें। आप वहां अपना नाम, ईमेल और फोन नंबर बदल सकते हैं।'
                        : 'To update your profile, go to the Profile tab and tap on "Edit Profile". You can modify your name, email, and phone number there.',
                  ),
                  _buildFAQItem(
                    context,
                    Get.locale?.languageCode == 'hi'
                        ? 'मैं अपना पासवर्ड कैसे बदलूं?'
                        : 'How do I change my password?',
                    Get.locale?.languageCode == 'hi'
                        ? 'अपना पासवर्ड बदलने के लिए, प्रोफाइल टैब पर जाएं, "सुरक्षा" पर टैप करें और "पासवर्ड बदलें" चुनें।'
                        : 'To change your password, go to the Profile tab, tap on "Security", and select "Change Password".',
                  ),
                  _buildFAQItem(
                    context,
                    Get.locale?.languageCode == 'hi'
                        ? 'मैं सपोर्ट से कैसे संपर्क करूं?'
                        : 'How do I contact support?',
                    Get.locale?.languageCode == 'hi'
                        ? 'आप abtaone@gmail.com पर ईमेल करके या हमारी हेल्पलाइन 9354136844, 9729136844 पर कॉल करके हमारी सपोर्ट टीम से संपर्क कर सकते हैं।'
                        : 'You can contact our support team by emailing abtaone@gmail.com or calling our helpline at 9354136844, 9729136844.',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context,
                Get.locale?.languageCode == 'hi'
                    ? 'हमसे संपर्क करें'
                    : 'Contact Us',
                [
                  _buildContactItem(
                    context,
                    Icons.email_outlined,
                    Get.locale?.languageCode == 'hi' ? 'ईमेल' : 'Email',
                    'abtaone@gmail.com',
                  ),
                  _buildContactItem(
                    context,
                    Icons.phone_outlined,
                    Get.locale?.languageCode == 'hi' ? 'मोबाइल' : 'Mobile',
                    '9354136844, 9729136844',
                  ),
                  _buildContactItem(
                    context,
                    Icons.language_outlined,
                    Get.locale?.languageCode == 'hi' ? 'वेबसाइट' : 'Website',
                    'www.abtaone.com',
                  ),
                  _buildContactItem(
                    context,
                    Icons.location_on_outlined,
                    Get.locale?.languageCode == 'hi' ? 'पता' : 'Address',
                    Get.locale?.languageCode == 'hi'
                        ? '101, 1st Floor, Shri Dada Mota Mandir,\nBharthal, Sector-26, Dwarka,\nNew Delhi-110077'
                        : '101, 1st Floor, Shri Dada Mota Mandir,\nBharthal, Sector-26, Dwarka,\nNew Delhi-110077',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleMedium?.color,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              answer,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleMedium?.color,
          ),
        ),
        subtitle: Text(
          value,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}
