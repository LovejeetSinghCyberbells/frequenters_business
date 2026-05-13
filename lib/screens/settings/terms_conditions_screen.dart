import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading: CustomBackButton(
          size: 35,
        ),
        centerTitle: true,
        title: const Text(
          'Terms & Conditions',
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
              "By using Frequenters, you agree to the following Terms & Conditions. "
              "Please read them carefully before continuing to use the app.",
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 30),
            const Text(
              'General Terms',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildBullet(
              "Account Responsibility",
              "You are responsible for maintaining the confidentiality of your account information.",
            ),
            _buildBullet(
              "Fair Usage",
              "Any misuse of the app or fraudulent check-ins may result in suspension.",
            ),
            _buildBullet(
              "Business Partnerships",
              "Rewards and offers are subject to availability and may change at any time.",
            ),
            const SizedBox(height: 30),
            const Text(
              'Points & Rewards',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildBullet(
              "Point Expiry",
              "Your earned points may expire based on our reward policy updates.",
            ),
            _buildBullet(
              "Non-transferable",
              "Points and rewards cannot be transferred, exchanged, or sold.",
            ),
            _buildBullet(
              "Redemption Rules",
              "Business owners may set specific terms for redemption.",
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
