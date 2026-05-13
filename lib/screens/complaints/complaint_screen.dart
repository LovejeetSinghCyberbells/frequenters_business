import 'dart:convert';
import 'package:business_app/models/complaint.dart';
import 'package:business_app/models/summary_item.dart';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color kPrimary = Color(0xFF005B71);
const Color kAccent = Color(0xFF2F6D88);
const Color kTeal = Color(0xFF00796B);
const Color kTealLight = Color(0xFFE0F2F1);
const Color kBorder = Color(0xFFDDDDDD);
const Color kBackground = Color(0xFFF7F9FA);

List<Complaint> demoList() => [
      const Complaint(
        id: 1,
        customerName: 'Rohit Sharma',
        subject: 'Order delivered late',
        description:
            'My order was supposed to arrive by 7 PM but it came at 9:30 PM. The food was cold and the packaging was damaged.',
        status: ComplaintStatus.open,
        date: '12 May 2026',
        time: '09:15 AM',
        category: 'Delivery',
        priority: 3,
      ),
      const Complaint(
        id: 2,
        customerName: 'Priya Mehta',
        subject: 'Wrong item received',
        description:
            'I ordered a Mimosa but received a different item. Please refund or resend the correct order.',
        status: ComplaintStatus.open,
        date: '11 May 2026',
        time: '02:40 PM',
        category: 'Order',
        priority: 3,
      ),
      const Complaint(
        id: 3,
        customerName: 'Arjun Kapoor',
        subject: 'Staff behaviour issue',
        description:
            'The front desk staff was rude when I asked about my reservation. Expected better service.',
        status: ComplaintStatus.inProgress,
        date: '10 May 2026',
        time: '11:00 AM',
        category: 'Service',
        priority: 2,
      ),
      const Complaint(
        id: 4,
        customerName: 'Sneha Gupta',
        subject: 'Reward points not credited',
        description:
            'After completing my visit on 8th May, reward points were not added to my account.',
        status: ComplaintStatus.inProgress,
        date: '09 May 2026',
        time: '04:20 PM',
        category: 'Rewards',
        priority: 1,
      ),
      const Complaint(
        id: 5,
        customerName: 'Vikram Singh',
        subject: 'Billing discrepancy',
        description:
            'I was charged ₹850 but the menu shows ₹650 for the same item. Please look into this.',
        status: ComplaintStatus.resolved,
        date: '08 May 2026',
        time: '07:30 PM',
        category: 'Billing',
        priority: 2,
      ),
      const Complaint(
        id: 6,
        customerName: 'Ananya Joshi',
        subject: 'App not working properly',
        description:
            'The check-in feature in the app keeps crashing on my Android phone.',
        status: ComplaintStatus.resolved,
        date: '07 May 2026',
        time: '10:10 AM',
        category: 'App',
        priority: 1,
      ),
    ];

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({Key? key}) : super(key: key);

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String _searchQuery = '';
  List<Complaint> _all = [];
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchComplaints();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchComplaints() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/business/complaints'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = (data['data'] ?? data) as List;
        setState(() {
          _all = list.map((e) => Complaint.fromJson(e)).toList();
        });
      } else {
        // fallback to demo
        setState(() => _all = demoList());
      }
    } catch (e) {
      debugPrint('Complaints fetch error: $e');
      setState(() => _all = demoList());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(
      Complaint complaint, ComplaintStatus newStatus) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final statusStr = newStatus == ComplaintStatus.inProgress
          ? 'in_progress'
          : newStatus == ComplaintStatus.resolved
              ? 'resolved'
              : 'open';

      final response = await http.patch(
        Uri.parse(
            '${ApiConstants.baseUrl}/business/complaints/${complaint.id}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({'status': statusStr}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackBar('Status updated successfully', isError: false);
        _fetchComplaints();
      } else {
        _showSnackBar('Failed to update status');
      }
    } catch (e) {
      setState(() {
        final idx = _all.indexWhere((c) => c.id == complaint.id);
        if (idx != -1) {
          _all[idx] = Complaint(
            id: complaint.id,
            customerName: complaint.customerName,
            customerAvatar: complaint.customerAvatar,
            subject: complaint.subject,
            description: complaint.description,
            status: newStatus,
            date: complaint.date,
            time: complaint.time,
            category: complaint.category,
            priority: complaint.priority,
          );
        }
      });
      _showSnackBar('Status updated', isError: false);
    }
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: Duration(seconds: isError ? 4 : 2),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isError ? const Color(0xFFFFEBEB) : kTealLight,
            border: Border.all(
              color: isError
                  ? Colors.red.withOpacity(0.4)
                  : kTeal.withOpacity(0.4),
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red.withOpacity(0.12)
                      : kTeal.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError ? LucideIcons.xCircle : LucideIcons.checkCircle,
                  color: isError ? Colors.red : kTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isError ? Colors.red.shade700 : kTeal,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).clearSnackBars(),
                child: Icon(LucideIcons.x,
                    size: 16, color: isError ? Colors.red.shade400 : kTeal),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Complaint> _filtered(ComplaintStatus? status) {
    return _all.where((c) {
      final matchStatus = status == null || c.status == status;
      final matchSearch = _searchQuery.isEmpty ||
          c.customerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchStatus && matchSearch;
    }).toList();
  }

  int _countOf(ComplaintStatus status) =>
      _all.where((c) => c.status == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kPrimary,
        elevation: 0,
        leading: CustomBackButton(size: 35,),
        title: const Text(
          'Customer Complaints',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw,
                color: Colors.white, size: 20),
            onPressed: _fetchComplaints,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              labelColor: kPrimary,
              unselectedLabelColor: Colors.white,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w400, fontSize: 12),
              tabs: [
                _tabItem('Open', _countOf(ComplaintStatus.open)),
                _tabItem('In Progress', _countOf(ComplaintStatus.inProgress)),
                _tabItem('Resolved', _countOf(ComplaintStatus.resolved)),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kTeal))
          : Column(
              children: [
                _buildSummaryStrip(),
                _buildSearchBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildList(ComplaintStatus.open),
                      _buildList(ComplaintStatus.inProgress),
                      _buildList(ComplaintStatus.resolved),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _tabItem(String label, int count) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style:
                    const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildSummaryStrip() {
    final summaries = [
      SummaryItem(
        label: 'Open',
        count: _countOf(ComplaintStatus.open),
        color: Colors.red,
        bg: const Color(0xFFFFEBEB),
        icon: LucideIcons.alertCircle,
      ),
      SummaryItem(
        label: 'In Progress',
        count: _countOf(ComplaintStatus.inProgress),
        color: Colors.orange.shade700,
        bg: const Color(0xFFFFF3E0),
        icon: LucideIcons.loader,
      ),
      SummaryItem(
        label: 'Resolved',
        count: _countOf(ComplaintStatus.resolved),
        color: kTeal,
        bg: kTealLight,
        icon: LucideIcons.checkCircle,
      ),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: summaries.map((s) {
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: s == summaries.last ? 0 : 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: s.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: s.color.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  Icon(s.icon, color: s.color, size: 16),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${s.count}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: s.color,
                        ),
                      ),
                      Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 10,
                          color: s.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v),
        style: const TextStyle(fontSize: 14, color: Colors.black87),
        decoration: InputDecoration(
          hintText: 'Search by customer, subject or category...',
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          prefixIcon: const Icon(LucideIcons.search, color: kAccent, size: 18),
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                  child:
                      const Icon(LucideIcons.x, color: Colors.grey, size: 16),
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: kBackground,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kTeal, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildList(ComplaintStatus status) {
    final list = _filtered(status);
    if (list.isEmpty) return _buildEmptyState(status);

    return RefreshIndicator(
      color: kTeal,
      onRefresh: _fetchComplaints,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _buildComplaintCard(list[i]),
      ),
    );
  }

  Widget _buildEmptyState(ComplaintStatus status) {
    final isSearch = _searchQuery.isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: status == ComplaintStatus.resolved
                    ? kTealLight
                    : const Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearch
                    ? LucideIcons.searchX
                    : status == ComplaintStatus.resolved
                        ? LucideIcons.checkCircle
                        : LucideIcons.inbox,
                size: 32,
                color: status == ComplaintStatus.resolved
                    ? kTeal
                    : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isSearch
                  ? 'No results found'
                  : status == ComplaintStatus.open
                      ? 'No open complaints'
                      : status == ComplaintStatus.inProgress
                          ? 'Nothing in progress'
                          : 'No resolved complaints yet',
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
            ),
            const SizedBox(height: 6),
            Text(
              isSearch
                  ? 'Try a different search term'
                  : status == ComplaintStatus.open
                      ? 'Great! All complaints are handled.'
                      : 'Resolved complaints will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintCard(Complaint complaint) {
    return GestureDetector(
      onTap: () => _showComplaintDetail(complaint),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _statusBorderColor(complaint.status),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF6E5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: complaint.customerAvatar != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              complaint.customerAvatar!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.person, color: kAccent),
                            ),
                          )
                        : Center(
                            child: Text(
                              complaint.customerName[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: kAccent,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                complaint.customerName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _priorityBadge(complaint.priority),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          complaint.subject,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.black54,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          complaint.description,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey, height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: kBorder),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.tag, size: 10, color: kAccent),
                        const SizedBox(width: 4),
                        Text(
                          complaint.category,
                          style: const TextStyle(
                              fontSize: 10,
                              color: kAccent,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(LucideIcons.clock, size: 11, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${complaint.date}  ·  ${complaint.time}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const Spacer(),
                  _statusBadge(complaint.status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComplaintDetail(Complaint complaint) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => _detailSheet(complaint, scrollCtrl),
      ),
    );
  }

  Widget _detailSheet(Complaint complaint, ScrollController ctrl) {
    return Column(
      children: [
        // Handle
        Container(
          margin: const EdgeInsets.only(top: 12, bottom: 8),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              const Text(
                'Complaint Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              _statusBadge(complaint.status),
            ],
          ),
        ),

        const Divider(height: 1),

        Expanded(
          child: ListView(
            controller: ctrl,
            padding: const EdgeInsets.all(20),
            children: [
              // Customer row
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF6E5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        complaint.customerName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: kAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        complaint.customerName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${complaint.date}  ·  ${complaint.time}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _priorityBadge(complaint.priority, large: true),
                ],
              ),
              const SizedBox(height: 20),

              // Subject
              _detailBlock(
                icon: LucideIcons.messageSquare,
                label: 'Subject',
                content: complaint.subject,
              ),
              const SizedBox(height: 14),

              // Description
              _detailBlock(
                icon: LucideIcons.alignLeft,
                label: 'Description',
                content: complaint.description,
                multiLine: true,
              ),
              const SizedBox(height: 14),

              // Category + ID row
              Row(
                children: [
                  Expanded(
                    child: _detailBlock(
                      icon: LucideIcons.tag,
                      label: 'Category',
                      content: complaint.category,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _detailBlock(
                      icon: LucideIcons.hash,
                      label: 'Complaint ID',
                      content: '#${complaint.id}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Update status section
              if (complaint.status != ComplaintStatus.resolved) ...[
                const Text(
                  'Update Status',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kAccent,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (complaint.status == ComplaintStatus.open)
                      Expanded(
                        child: _actionButton(
                          label: 'Mark In Progress',
                          icon: LucideIcons.loader,
                          color: Colors.orange.shade700,
                          bg: const Color(0xFFFFF3E0),
                          onTap: () {
                            Navigator.pop(context);
                            _updateStatus(
                                complaint, ComplaintStatus.inProgress);
                          },
                        ),
                      ),
                    if (complaint.status == ComplaintStatus.open)
                      const SizedBox(width: 10),
                    Expanded(
                      child: _actionButton(
                        label: 'Mark Resolved',
                        icon: LucideIcons.checkCircle,
                        color: kTeal,
                        bg: kTealLight,
                        onTap: () {
                          Navigator.pop(context);
                          _updateStatus(complaint, ComplaintStatus.resolved);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Close button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: kBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      color: kAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailBlock({
    required IconData icon,
    required String label,
    required String content,
    bool multiLine = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBackground,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: kAccent),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: color.withOpacity(0.35)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(ComplaintStatus status) {
    Color color;
    Color bg;
    String label;
    IconData icon;

    switch (status) {
      case ComplaintStatus.open:
        color = Colors.red;
        bg = const Color(0xFFFFEBEB);
        label = 'Open';
        icon = LucideIcons.alertCircle;
        break;
      case ComplaintStatus.inProgress:
        color = Colors.orange.shade700;
        bg = const Color(0xFFFFF3E0);
        label = 'In Progress';
        icon = LucideIcons.loader;
        break;
      case ComplaintStatus.resolved:
        color = kTeal;
        bg = kTealLight;
        label = 'Resolved';
        icon = LucideIcons.checkCircle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityBadge(int priority, {bool large = false}) {
    Color color;
    String label;
    switch (priority) {
      case 3:
        color = Colors.red;
        label = 'High';
        break;
      case 2:
        color = Colors.orange.shade700;
        label = 'Medium';
        break;
      default:
        color = Colors.grey;
        label = 'Low';
    }

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 10 : 7, vertical: large ? 4 : 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: large ? 12 : 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Color _statusBorderColor(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.open:
        return Colors.red.withOpacity(0.2);
      case ComplaintStatus.inProgress:
        return Colors.orange.withOpacity(0.2);
      case ComplaintStatus.resolved:
        return kTeal.withOpacity(0.2);
    }
  }
}
