import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class CollabDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> collabData;

  const CollabDetailsScreen({Key? key, required this.collabData})
      : super(key: key);

  // Sample data constructor for testing
  factory CollabDetailsScreen.sample() {
    return CollabDetailsScreen(
      collabData: {
        "creator_business_id": 42,
        "partner_business_id": 4,
        "target_business_type": "Cafe",
        "description":
            "We are looking for a local coffee shop to collaborate for a co-event.",
        "start_date": "2026-05-15",
        "end_date": "2026-05-16",
        "is_active": 1,
        "contact_name": "John Doe",
        "contact_email": "john@cafe.com",
        "contact_phone": "9999999999",
        "social_links":
            "https://instagram.com/ourcafe, https://instagram.com/ourcafe2, https://instagram.com/ourcafe3",
      },
    );
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return 'N/A';
    try {
      final parts = date.split('-');
      if (parts.length != 3) return date;
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      final month = int.tryParse(parts[1]) ?? 0;
      return '${months[month]} ${parts[2]}, ${parts[0]}';
    } catch (_) {
      return date;
    }
  }

  List<String> _parseSocialLinks(String? links) {
    if (links == null || links.isEmpty) return [];
    return links
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isActive = collabData['is_active'] == 1;
    final socialLinks = _parseSocialLinks(collabData['social_links']);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        leading:CustomBackButton(size: 35,),
        centerTitle: true,
        title: const Text(
          'Collaboration Details',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Status Badge ──────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _SectionHeader(title: 'Business Information'),
                  _StatusBadge(isActive: isActive),
                ],
              ),
              const SizedBox(height: 20),

              // ── Business Info ─────────────────────────────────────
              _DetailCard(
                children: [
                  _DetailRow(
                    icon: Icons.store_outlined,
                    label: 'Creator Business ID',
                    value:
                        collabData['creator_business_id']?.toString() ?? 'N/A',
                  ),
                  const _Divider(),
                  _DetailRow(
                    icon: Icons.handshake_outlined,
                    label: 'Partner Business ID',
                    value:
                        collabData['partner_business_id']?.toString() ?? 'N/A',
                  ),
                  const _Divider(),
                  _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Target Business Type',
                    value: collabData['target_business_type'] ?? 'N/A',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Description ───────────────────────────────────────
              const _SectionHeader(title: 'Description'),
              const SizedBox(height: 12),
              _DetailCard(
                children: [
                  Text(
                    collabData['description'] ?? 'No description provided.',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Duration ──────────────────────────────────────────
              const _SectionHeader(title: 'Duration'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateCard(
                      label: 'Start Date',
                      date: _formatDate(collabData['start_date']),
                      icon: Icons.calendar_today_outlined,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _DateCard(
                      label: 'End Date',
                      date: _formatDate(collabData['end_date']),
                      icon: Icons.event_outlined,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Contact Info ──────────────────────────────────────
              const _SectionHeader(title: 'Contact Info'),
              const SizedBox(height: 12),
              _DetailCard(
                children: [
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Contact Name',
                    value: collabData['contact_name'] ?? 'N/A',
                  ),
                  const _Divider(),
                  _DetailRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: collabData['contact_email'] ?? 'N/A',
                    copyable: true,
                  ),
                  const _Divider(),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: collabData['contact_phone'] ?? 'N/A',
                    copyable: true,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Social Links ──────────────────────────────────────
              if (socialLinks.isNotEmpty) ...[
                const _SectionHeader(title: 'Social Media Links'),
                const SizedBox(height: 12),
                _DetailCard(
                  children: [
                    ...socialLinks.asMap().entries.map((entry) {
                      final index = entry.key;
                      final link = entry.value;
                      return Column(
                        children: [
                          _SocialLinkRow(link: link),
                          if (index < socialLinks.length - 1) const _Divider(),
                        ],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // ── Action Buttons ────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Decline',
                      onPressed: () => Navigator.pop(context),
                      isOutlined: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ActionButton(
                      label: 'Accept',
                      onPressed: () {
                        // TODO: handle accept
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.black54,
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? Colors.green.shade300 : Colors.red.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            size: 8,
            color: isActive ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 6),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isActive ? Colors.green.shade700 : Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Detail Card ──────────────────────────────────────────────────────────────

class _DetailCard extends StatelessWidget {
  final List<Widget> children;
  const _DetailCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ─── Detail Row ───────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  // ─── Detail Row ───────────────────────────────────────────────────────────────

  Future<void> _handleTap(BuildContext context) async {
    final lower = label.toLowerCase();
    Uri uri;

    if (lower.contains('email')) {
      uri = Uri(scheme: 'mailto', path: value);
    } else if (lower.contains('phone')) {
      uri = Uri(scheme: 'tel', path: value);
    } else {
      return;
    }

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open $value'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool get _isTappable {
    final lower = label.toLowerCase();
    return lower.contains('email') || lower.contains('phone');
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _isTappable ? () => _handleTap(context) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF005B71)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: _isTappable
                          ? const Color(0xFF1F6E8C)
                          : Colors.black87,
                      decoration: _isTappable
                          ? TextDecoration.underline
                          : TextDecoration.none,
                      decorationColor: const Color(0xFF1F6E8C),
                    ),
                  ),
                ],
              ),
            ),
            if (label.toLowerCase().contains('email') ||
                label.toLowerCase().contains('phone'))
              Icon(
                label.toLowerCase().contains('email')
                    ? Icons.email
                    : Icons.phone,
                size: 18,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: Colors.grey.shade200);
  }
}

class _DateCard extends StatelessWidget {
  final String label;
  final String date;
  final IconData icon;

  const _DateCard({
    required this.label,
    required this.date,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF005B71).withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF005B71)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            date,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF005B71),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Social Link Row ──────────────────────────────────────────────────────────

class _SocialLinkRow extends StatelessWidget {
  final String link;
  const _SocialLinkRow({required this.link});

  // ─── Social Link Row ──────────────────────────────────────────────────────────

  Future<void> _openLink(BuildContext context) async {
    try {
      final uri = Uri.parse(link);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open $link'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openLink(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            const Icon(Icons.link_outlined, size: 20, color: Color(0xFF005B71)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                link,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1F6E8C),
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFF1F6E8C),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.open_in_browser,
              size: 18,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isOutlined;
  final bool isLoading;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.isOutlined = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          side: const BorderSide(color: Color(0xFF1F6E8C)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1F6E8C),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1F6E8C),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
    );
  }
}
