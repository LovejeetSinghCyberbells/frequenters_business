import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading: CustomBackButton(size: 35,),
        centerTitle: true,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            const Text(
              "Your privacy is important to us. This Privacy Policy explains "
              "how Frequenters collects, uses, and protects your information.",
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 30),
            const Text(
              'Information We Collect',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildBullet(
              "Personal Information",
              "Includes your name, email, contact details, and profile data.",
            ),
            _buildBullet(
              "Location Data",
              "Used only for check-ins and discovering nearby businesses.",
            ),
            _buildBullet(
              "Usage Data",
              "App usage and interaction data helps us improve the service.",
            ),
            const SizedBox(height: 30),
            const Text(
              'How We Use Your Data',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildBullet(
              "Improve User Experience",
              "We analyze data to provide better recommendations and app performance.",
            ),
            _buildBullet(
              "Secure Transactions",
              "Your information is encrypted and securely stored.",
            ),
            _buildBullet(
              "No Unauthorized Sharing",
              "We never sell or share your personal data without your consent.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBullet(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.dot, size: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
