import 'package:flutter/material.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(onTap:Get.back,child: Image.asset('assets/icons/leftArrow.png'),),
        title: const Text('Terms & Conditions'),
        backgroundColor: kColorConstants.klPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Last Updated: August 2025',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Introduction
            const Text(
              'Welcome to BTB (Bigger Than Basketball)!',
              style: TextStyle(color:Colors.black,fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('These Terms and Conditions govern your use of the BTB mobile application and services. By accessing or using our app, you agree to be bound by these Terms.',
              style: TextStyle(color:Colors.black,height: 1.3),
            ),
            const SizedBox(height: 30),

            // 1. Account Terms
            _buildSectionHeader('1. Account Registration'),
            _buildSectionContent(
                '• You must be at least 13 years old to use our services\n'
                    '• You are responsible for maintaining the confidentiality of your account credentials\n'
                    '• You agree to provide accurate and complete information during registration\n'
                    '• BTB reserves the right to suspend or terminate accounts that violate these terms'
            ),
            const SizedBox(height: 25),

            // 2. User Conduct
            _buildSectionHeader('2. User Conduct'),
            _buildSectionContent(
                'Users agree not to:\n'
                    '• Post unreliable, abusive, or illegal content\n'
                    '• Harass, threaten, or intimidate other users\n'
                    '• Impersonate any person or entity\n'
                    '• Engage in unauthorized commercial activities\n'
                    '• Violate any applicable laws or regulations\n'
                    '• Attempt to gain unauthorized access to other accounts or systems'
            ),
            const SizedBox(height: 25),

            // 3. Content Ownership
            _buildSectionHeader('3. Content Ownership'),
            _buildSectionContent(
                '• Users retain ownership of content they create and share\n'
                    '• By posting content, you grant BTB a license to use, display, and distribute it\n'
                    '• BTB reserves the right to remove any content that violates these terms\n'
                    '• All app design, code, and branding are property of BTB'
            ),
            const SizedBox(height: 25),

            // 4. Transactions and Payments
            _buildSectionHeader('4. Sharing \& Networking'),
            _buildSectionContent(
              '• BTB supports End-to-End Encryption, providing you with a personal space to interact with ease\n'
                '• All users are accountable for all the data shared personally on BTB\n'
                    '• BTB uses ensures legal verification. In case of ambiguity, respective accounts are instantly removed from database \n'
            ),
            const SizedBox(height: 25),

            // 5. Privacy
            _buildSectionHeader('5. Privacy and Data Protection'),
            _buildSectionContent(
                '• We collect and use your information as described in our Privacy Policy\n'
                    '• We implement security measures to protect your data\n'
                    '• We may use cookies and similar technologies to enhance your experience\n'
                    '• User data may be used for app improvement and personalized experiences'
            ),
            const SizedBox(height: 25),

            // 6. Intellectual Property
            _buildSectionHeader('6. Intellectual Property'),
            _buildSectionContent(
                '• The BTB name, logo, and all related graphics are trademarks of BTB\n'
                    '• All app content, features, and functionality are owned by BTB\n'
                    '• You may not copy, modify, or create derivative works without permission\n'
                    '• Any unauthorized use may violate copyright, trademark, and other laws'
            ),
            const SizedBox(height: 25),

            // 7. Termination
            _buildSectionHeader('7. Termination'),
            _buildSectionContent(
                '• BTB may terminate or suspend your account for violations of these terms\n'
                    '• You may terminate your account at any time through app settings\n'
                    '• Upon termination, your right to use the app will immediately cease\n'
                    '• Certain provisions will survive termination, including ownership provisions'
            ),
            const SizedBox(height: 25),

            // 8. Limitation of Liability
            _buildSectionHeader('8. Limitation of Liability'),
            _buildSectionContent(
                '• BTB is not liable for any indirect, incidental, or consequential damages\n'
                    '• We are not responsible for user-generated content or third-party links\n'
                    '• Some jurisdictions do not allow limitations of liability, so these limitations may not apply to you'
            ),
            const SizedBox(height: 25),

            // 9. Changes to Terms
            _buildSectionHeader('9. Changes to Terms'),
            _buildSectionContent(
                '• BTB may modify these terms at any time\n'
                    '• We will provide notice of significant changes through the app\n'
                    '• Continued use after changes constitutes acceptance of modified terms\n'
                    '• We encourage periodic review of these terms'
            ),
            const SizedBox(height: 25),

            // 10. Governing Law
            _buildSectionHeader('10. Governing Law'),
            _buildSectionContent(
                '• These terms are governed by the laws of the jurisdiction where BTB is established\n'
                    '• Any disputes will be resolved in the courts of that jurisdiction\n'
                    '• If any provision is found invalid, the remaining provisions will remain in effect'
            ),
            const SizedBox(height: 25),

            // Contact Information
            _buildSectionHeader('Contact Us'),
            const SizedBox(height: 10),
            const Text(
              'If you have any questions about these Terms and Conditions, please contact us at:',
              style: TextStyle(fontStyle:FontStyle.italic,color:Colors.black45, height: 1.5),
            ),
            const SizedBox(height: 10),
            const Text(
              'support@btbapp.com\n'
                  '+1 (302) 384-5088\n'
                  'Karim Sidibay\n'
                  'Owner BTB\n',
              style: TextStyle(height: 1.8,color: Colors.black),
            ),
            const SizedBox(height: 30),

            // Acceptance Button
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                /*style: ElevatedButton.styleFrom(
                  backgroundColor: kColorConstants.klHyperTextColor,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),*/
                child: const Text(
                  'I Understand',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: kColorConstants.klHyperTextColor,
      ),
    );
  }

  Widget _buildSectionContent(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: kColorConstants.kdGreyColor2,
        fontSize: 14,
        height: 1.6,
      ),
    );
  }
}