import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _featureController = TextEditingController();

  // Map to track expanded/collapsed state of FAQ items
  final Map<String, bool> _expandedItems = {};

  // FAQ data
  final List<Map<String, String>> _faqItems = [
    {
      'title': 'What is Frequenters?',
      'content':
          'Frequenters is a local discovery and loyalty rewards app that connects customers with nearby businesses. Explore restaurants, cafes, salons, and more — earn reward points every time you visit, and redeem them for exclusive deals and offers.'
    },
    {
      'title': 'What kind of rewards can I redeem my points for?',
      'content':
          'You can redeem your points for a variety of rewards including discounts, free items, exclusive offers, and special deals from your favourite local businesses. Each business sets its own reward tiers, so the more you visit, the better the perks.'
    },
    {
      'title': 'Can I discover events and offers near me?',
      'content':
          'Yes! Frequenters shows you real-time events, promotions, and exclusive offers from businesses near your location. Simply browse the Explore section to find what\'s happening around you today.'
    },
  ];

// Guides data
  final List<Map<String, String>> _guideItems = [
    {
      'title': 'How do I earn rewards on Frequenters?',
      'content':
          '1. Visit any participating business listed on Frequenters.\n2. Open the app and tap "Check In" at the business location.\n3. Points are automatically credited to your account.\n4. Track your points in the Rewards section.\n5. Once you hit a reward threshold, tap "Redeem" to claim your offer.\n\nTip: Some businesses offer bonus points during special events or off-peak hours — keep an eye on notifications!'
    },
    {
      'title': 'How do I get started with Frequenters?',
      'content':
          '1. Download the Frequenters app from the App Store or Google Play.\n2. Tap "Sign Up" and create your free account.\n3. Allow location permission to discover businesses near you.\n4. Browse the home screen to explore local businesses, offers, and events.\n5. Visit a business and check in to earn your first reward points.\n\nTip: Complete your profile to unlock a welcome bonus on your first check-in!'
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _featureController.dispose();
    super.dispose();
  }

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
          "Help Center",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                "What's popping? How can we assist?",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              // Search bar
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // FAQs section
              const Text(
                "FAQ's",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              // FAQ items
              ..._buildFaqItems(_faqItems),

              const SizedBox(height: 24),
              // How to "Guides" section
              const Text(
                "How to \"Guides\"",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              // Guide items
              ..._buildFaqItems(_guideItems),

              const SizedBox(height: 24),
              // Support options
              Row(
                children: [
                  Expanded(
                    child: _buildSupportOption(
                      icon: Icons.chat_bubble_outline,
                      title: "Chat with us",
                      subtitle: "Get an instant reply",
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSupportOption(
                      icon: Icons.confirmation_number_outlined,
                      title: "Raise a Ticket",
                      subtitle: "Lorem Ipsum text",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              // Feature suggestion
              const Text(
                "Tell us what new features you want?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _featureController,
                  decoration: const InputDecoration(
                    hintText: 'Suggest a Feature',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  maxLines: 6,
                ),
              ),
              const SizedBox(height: 24),
              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle submission
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C7A9C),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Submit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFaqItems(List<Map<String, String>> items) {
    return items.map((item) {
      final title = item['title'] ?? '';
      _expandedItems.putIfAbsent(title, () => false);

      return Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedItems[title] = !(_expandedItems[title] ?? false);
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    _expandedItems[title] ?? false
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
          if (_expandedItems[title] ?? false)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                item['content'] ?? 'Content not available',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
        ],
      );
    }).toList();
  }

  Widget _buildSupportOption({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF2C7A9C), size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
