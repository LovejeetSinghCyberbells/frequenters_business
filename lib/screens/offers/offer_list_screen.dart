import 'dart:convert';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OffersListScreen extends StatefulWidget {
  const OffersListScreen({Key? key}) : super(key: key);

  @override
  State<OffersListScreen> createState() => _OffersListScreenState();
}

class _OffersListScreenState extends State<OffersListScreen> {
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  List<dynamic> _offers = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadTokenAndFetch();
  }

  Future<void> _loadTokenAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token == null && mounted) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    await _fetchOffers();
  }

  Future<void> _fetchOffers({int page = 1}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      int? businessId;
      try {
        businessId = prefs.getInt('business_id');
      } catch (_) {
        final raw = prefs.getString('business_id');
        businessId = int.tryParse(raw ?? '');
      }

      if (businessId == null) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Business ID not found. Please log in again.';
          _isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/business/offer-listing',
        ),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      debugPrint('Offers status: ${response.statusCode}');
      debugPrint('Offers body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final pagination = data['data'];
        setState(() {
          _offers = pagination['offers'] ?? [];
          _currentPage = pagination['current_page'] ?? 1;
          _lastPage = pagination['last_page'] ?? 1;
          _total = pagination['total'] ?? 0;
          _isLoading = false;
        });
      } else {
        final error = json.decode(response.body);
        setState(() {
          _hasError = true;
          _errorMessage = error['message'] ?? 'Failed to load offers';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching offers: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Something went wrong. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  // ── Map API enum to display label ──
  String _applicableUsersLabel(String value) {
    switch (value) {
      case 'new':
        return 'New Users';
      case 'regular':
        return 'Regular Users';
      case 'daily':
        return 'Daily Users';
      default:
        return value;
    }
  }

  Color _applicableUsersColor(String value) {
    switch (value) {
      case 'new':
        return Colors.blue;
      case 'regular':
        return Colors.orange;
      case 'daily':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  // ──────────────────── BUILD ────────────────────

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
          'Current Offers',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () => _fetchOffers(page: _currentPage),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, '/createOffer');
          // Refresh list when returning from add screen
          _fetchOffers();
        },
        backgroundColor: const Color(0xFF005B71),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Offer',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF005B71)),
      );
    }

    if (_hasError) {
      return _buildErrorState();
    }

    if (_offers.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // ── Summary Header ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFF005B71).withOpacity(0.05),
          child: Text(
            '$_total offer${_total == 1 ? '' : 's'} found',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // ── Offers List ──
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF005B71),
            onRefresh: () => _fetchOffers(page: _currentPage),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _offers.length + (_lastPage > 1 ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == _offers.length) {
                  return _buildPagination();
                }
                return _OfferCard(
                  offer: _offers[index],
                  applicableUsersLabel: _applicableUsersLabel,
                  applicableUsersColor: _applicableUsersColor,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchOffers,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005B71),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer_outlined,
                size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'No Offers Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first offer to attract more customers.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(context, '/createOffer');
                _fetchOffers();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005B71),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Create Offer',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentPage > 1
              ? () => _fetchOffers(page: _currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
          color: const Color(0xFF005B71),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF005B71).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Page $_currentPage of $_lastPage',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF005B71),
            ),
          ),
        ),
        IconButton(
          onPressed: _currentPage < _lastPage
              ? () => _fetchOffers(page: _currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
          color: const Color(0xFF005B71),
        ),
      ],
    );
  }
}

// ─── Offer Card ───────────────────────────────────────────────────────────────

class _OfferCard extends StatelessWidget {
  final Map<String, dynamic> offer;
  final String Function(String) applicableUsersLabel;
  final Color Function(String) applicableUsersColor;

  const _OfferCard({
    required this.offer,
    required this.applicableUsersLabel,
    required this.applicableUsersColor,
  });

  @override
  Widget build(BuildContext context) {
    final applicableUsers = offer['applicable_users'] ?? '';
    final color = applicableUsersColor(applicableUsers);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card Header ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF005B71).withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_offer,
                      size: 16,
                      color: Color(0xFF005B71),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Offer #${offer['id']}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF005B71),
                      ),
                    ),
                  ],
                ),
                Text(
                  offer['createdAt'] ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
    
          // ── Card Body ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ── Discount Icon ──
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF005B71).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.percent_rounded,
                    color: Color(0xFF005B71),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
    
                // ── Title + Badge ──
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer['title'] ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _UserBadge(
                        label: applicableUsersLabel(applicableUsers),
                        color: color,
                      ),
                    ],
                  ),
                ),
    
                // ── Arrow ──
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── User Badge ───────────────────────────────────────────────────────────────

class _UserBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _UserBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_outline, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}
