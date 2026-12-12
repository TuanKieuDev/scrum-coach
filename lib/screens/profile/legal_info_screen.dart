import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

enum LegalDocType { privacyPolicy, termsOfUse, disclaimer }

class LegalInfoScreen extends StatelessWidget {
  final LegalDocType type;

  const LegalInfoScreen({super.key, required this.type});

  String get _title {
    switch (type) {
      case LegalDocType.privacyPolicy:
        return 'Privacy Policy';
      case LegalDocType.termsOfUse:
        return 'Terms of Use';
      case LegalDocType.disclaimer:
        return 'About & Trademarks';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (type == LegalDocType.privacyPolicy) ..._buildPrivacyPolicy(context),
          if (type == LegalDocType.termsOfUse) ..._buildTermsOfUse(context),
          if (type == LegalDocType.disclaimer) ..._buildDisclaimer(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<Widget> _buildPrivacyPolicy(BuildContext context) {
    return [
      _buildSection(
        context,
        title: '1. Overview & Data Minimization',
        body:
            'Scrum Coach ("we", "our", or "the App") is designed with privacy first. We do not require account registration, and we do not collect, store, or transmit your personal name, exam scores, bookmarks, or study progress to any external servers.',
      ),
      _buildSection(
        context,
        title: '2. Local Device Storage',
        body:
            'All study progress, mock exam history, bookmarked questions, mistake bank items, display preferences, and target exam dates are stored exclusively locally on your device. You may permanently erase your study history at any time via Profile > Reset Study Progress or by uninstalling the App.',
      ),
      _buildSection(
        context,
        title: '3. Advertising (Google AdMob)',
        body:
            'To keep Scrum Coach free to access, the App displays advertisements served by Google AdMob. Google Mobile Ads SDK may automatically collect device identifiers (such as Advertising ID), coarse location, diagnostic data, and ad interaction metrics to serve relevant or non-personalized ads and prevent fraud, in accordance with Google\'s Privacy & Terms.',
      ),
      _buildSection(
        context,
        title: '4. Local Notifications',
        body:
            'If you opt in to Daily Study Reminders, notifications are scheduled locally on your device by the operating system. No push tokens or scheduling data leave your device. You can disable reminders at any time in Profile settings or system settings.',
      ),
      _buildSection(
        context,
        title: '5. Your Choices & Controls',
        body:
            'You can reset or limit ad tracking through your device settings (Android: Settings > Google > Ads; iOS: Settings > Privacy & Security > Tracking) and revoke notification permissions at any time.',
      ),
    ];
  }

  List<Widget> _buildTermsOfUse(BuildContext context) {
    return [
      _buildSection(
        context,
        title: '1. Educational Purpose Only',
        body:
            'Scrum Coach is an independent educational and exam-preparation tool intended to help candidates study concepts from the official Scrum Guide. Completing practice exams or achieving passing scores within this App does not guarantee passing any official certification assessment.',
      ),
      _buildSection(
        context,
        title: '2. Acceptable Use',
        body:
            'The App and its curated practice materials, explanations, and user interface are provided for personal, non-commercial study use. You agree not to reverse-engineer, redistribute, scrape, or republish the App\'s bundled content.',
      ),
      _buildSection(
        context,
        title: '3. No Warranty',
        body:
            'The App is provided on an "as is" and "as available" basis without warranties of any kind, express or implied. While every effort is made to align explanations with the 2020 Scrum Guide, users should always consult the official Scrum Guide as the definitive reference.',
      ),
    ];
  }

  List<Widget> _buildDisclaimer(BuildContext context) {
    return [
      Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 58,
                height: 58,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scrum Coach',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Version 1.0.0 • PSM I Exam Prep',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      _buildSection(
        context,
        title: 'Non-Affiliation & Trademark Notice',
        body:
            'Professional Scrum™, Professional Scrum Master™, PSM™, PSM I™, and Scrum.org™ are protected brands and registered trademarks of Scrum.org.\n\nScrum Coach is an independent exam preparation application and is NOT affiliated with, endorsed by, sponsored by, or officially connected to Scrum.org in any way.',
      ),
      _buildSection(
        context,
        title: 'Scrum Guide Attribution',
        body:
            'Scrum concepts and framework rules referenced in this application are based on the 2020 Scrum Guide™, authored by Ken Schwaber and Jeff Sutherland, offered for license under the Attribution Share-Alike license of Creative Commons (CC BY-SA 4.0).',
      ),
    ];
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
