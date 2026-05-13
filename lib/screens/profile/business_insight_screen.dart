import 'dart:convert';
import 'package:business_app/utils/constants.dart';
import 'package:business_app/widgets/custom_back_button.dart';
import 'package:fl_chart/fl_chart.dart';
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

class InsightSummary {
  final double totalRevenue;
  final int totalCustomers;
  final int totalCheckIns;
  final int totalRewardClaims;
  final double revenueGrowth; // % vs last period
  final double customerGrowth;
  final int openComplaints;
  final double avgRating;

  const InsightSummary({
    this.totalRevenue = 0,
    this.totalCustomers = 0,
    this.totalCheckIns = 0,
    this.totalRewardClaims = 0,
    this.revenueGrowth = 0,
    this.customerGrowth = 0,
    this.openComplaints = 0,
    this.avgRating = 0,
  });

  factory InsightSummary.fromJson(Map<String, dynamic> json) {
    return InsightSummary(
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalCustomers: json['total_customers'] ?? 0,
      totalCheckIns: json['total_checkins'] ?? 0,
      totalRewardClaims: json['total_reward_claims'] ?? 0,
      revenueGrowth: (json['revenue_growth'] ?? 0).toDouble(),
      customerGrowth: (json['customer_growth'] ?? 0).toDouble(),
      openComplaints: json['open_complaints'] ?? 0,
      avgRating: (json['avg_rating'] ?? 0).toDouble(),
    );
  }

  // Fallback demo data
  factory InsightSummary.demo() => const InsightSummary(
        totalRevenue: 48520,
        totalCustomers: 1240,
        totalCheckIns: 3870,
        totalRewardClaims: 526,
        revenueGrowth: 12.4,
        customerGrowth: 8.7,
        openComplaints: 3,
        avgRating: 4.6,
      );
}

class TopItem {
  final String name;
  final int count;
  final double revenue;
  TopItem({required this.name, required this.count, required this.revenue});

  factory TopItem.fromJson(Map<String, dynamic> json) => TopItem(
        name: json['name'] ?? '',
        count: json['count'] ?? 0,
        revenue: (json['revenue'] ?? 0).toDouble(),
      );
}

class BusinessInsightsScreen extends StatefulWidget {
  const BusinessInsightsScreen({Key? key}) : super(key: key);

  @override
  State<BusinessInsightsScreen> createState() => _BusinessInsightsScreenState();
}

class _BusinessInsightsScreenState extends State<BusinessInsightsScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String _selectedPeriod = 'Weekly';
  final List<String> _periods = ['Weekly', 'Monthly', 'Quarterly', 'Yearly'];

  InsightSummary _summary = InsightSummary.demo();

  // Chart spots per period
  final Map<String, List<FlSpot>> _chartData = {
    'Weekly': [
      FlSpot(0, 320),
      FlSpot(1, 410),
      FlSpot(2, 380),
      FlSpot(3, 500),
      FlSpot(4, 440),
      FlSpot(5, 390),
      FlSpot(6, 480),
    ],
    'Monthly': [
      FlSpot(0, 1200),
      FlSpot(1, 1800),
      FlSpot(2, 1500),
      FlSpot(3, 2100),
    ],
    'Quarterly': [
      FlSpot(0, 4200),
      FlSpot(1, 5800),
      FlSpot(2, 5100),
      FlSpot(3, 6700),
    ],
    'Yearly': [
      FlSpot(0, 14000),
      FlSpot(1, 18000),
      FlSpot(2, 15500),
      FlSpot(3, 21000),
      FlSpot(4, 19000),
      FlSpot(5, 24000),
      FlSpot(6, 20000),
      FlSpot(7, 17000),
      FlSpot(8, 22000),
      FlSpot(9, 18500),
      FlSpot(10, 23000),
      FlSpot(11, 26000),
    ],
  };

  final Map<String, List<String>> _chartLabels = {
    'Weekly': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'Monthly': ['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4'],
    'Quarterly': ['Q1', 'Q2', 'Q3', 'Q4'],
    'Yearly': [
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
    ],
  };

  final List<TopItem> _topItems = [
    TopItem(name: 'Mimosa', count: 184, revenue: 11960),
    TopItem(name: 'Weight Training', count: 97, revenue: 9600),
    TopItem(name: 'Classic Burger', count: 152, revenue: 7980),
    TopItem(name: 'Spa Package', count: 63, revenue: 6930),
    TopItem(name: 'Protein Shake', count: 210, revenue: 5250),
  ];

  // Customer visit split (pie)
  final List<_PieSegment> _visitSplit = [
    _PieSegment('New', 38, const Color(0xFF005B71)),
    _PieSegment('Returning', 47, kTeal),
    _PieSegment('Inactive', 15, const Color(0xFFB0BEC5)),
  ];

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/business/insights?period=${_selectedPeriod.toLowerCase()}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _summary = InsightSummary.fromJson(data['data'] ?? data);
        });
      }
      // Falls back to demo data if API fails — no crash
    } catch (e) {
      debugPrint('Insights fetch error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kPrimary,
        elevation: 0,
        leading: CustomBackButton(size: 35,),
        title: const Text(
          'Business Insights',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw,
                color: Colors.white, size: 20),
            onPressed: _fetchInsights,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kTeal))
          : RefreshIndicator(
              color: kTeal,
              onRefresh: _fetchInsights,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period selector
                    _buildPeriodSelector(),
                    const SizedBox(height: 20),

                    // KPI cards row 1
                    _buildKpiRow1(),
                    const SizedBox(height: 12),

                    // KPI cards row 2
                    _buildKpiRow2(),
                    const SizedBox(height: 24),

                    // Revenue chart
                    _buildRevenueChart(),
                    const SizedBox(height: 20),

                    // Customer split + rating side by side
                    _buildMiddleRow(),
                    const SizedBox(height: 20),

                    // Top performing items
                    _buildTopItems(),
                    const SizedBox(height: 20),

                    // Activity heatmap strip
                    _buildActivityStrip(),
                    const SizedBox(height: 20),

                    // Complaints banner
                    _buildComplaintsBanner(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _periods.map((p) {
          final selected = p == _selectedPeriod;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedPeriod = p);
              _fetchInsights();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? kPrimary : Colors.white,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: selected ? kPrimary : kBorder,
                ),
              ),
              child: Text(
                p,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? Colors.white : kAccent,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKpiRow1() {
    return Row(
      children: [
        Expanded(
          child: _kpiCard(
            icon: LucideIcons.indianRupee,
            label: 'Total Revenue',
            value: '₹${_formatNumber(_summary.totalRevenue)}',
            growth: _summary.revenueGrowth,
            iconBg: const Color(0xFFE8F5E9),
            iconColor: kTeal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _kpiCard(
            icon: LucideIcons.users,
            label: 'Total Customers',
            value: _formatCount(_summary.totalCustomers),
            growth: _summary.customerGrowth,
            iconBg: const Color(0xFFE3F2FD),
            iconColor: kAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiRow2() {
    return Row(
      children: [
        Expanded(
          child: _kpiCard(
            icon: LucideIcons.scanLine,
            label: 'Check-Ins',
            value: _formatCount(_summary.totalCheckIns),
            showGrowth: false,
            iconBg: const Color(0xFFFFF3E0),
            iconColor: Colors.orange.shade700,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _kpiCard(
            icon: LucideIcons.gift,
            label: 'Reward Claims',
            value: _formatCount(_summary.totalRewardClaims),
            showGrowth: false,
            iconBg: const Color(0xFFFCE4EC),
            iconColor: Colors.pink.shade600,
          ),
        ),
      ],
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required String label,
    required String value,
    double growth = 0,
    bool showGrowth = true,
    required Color iconBg,
    required Color iconColor,
  }) {
    final isPositive = growth >= 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              if (showGrowth && growth != 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEB),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive
                            ? LucideIcons.trendingUp
                            : LucideIcons.trendingDown,
                        size: 11,
                        color: isPositive ? kTeal : Colors.red,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${isPositive ? '+' : ''}${growth.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isPositive ? kTeal : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    final spots = _chartData[_selectedPeriod] ?? _chartData['Weekly']!;
    final labels = _chartLabels[_selectedPeriod] ?? _chartLabels['Weekly']!;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.3;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenue Trends',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '$_selectedPeriod overview',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: kTealLight,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '₹${_formatNumber(_summary.totalRevenue)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Chart
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withOpacity(0.15),
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= labels.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(labels[idx],
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 10)),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 46,
                      getTitlesWidget: (value, meta) {
                        if (value >= maxY) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          _formatNumber(value),
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 10),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (spots.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots
                        .map((s) => LineTooltipItem(
                              '₹${_formatNumber(s.y)}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ))
                        .toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: kTeal,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                        radius: 4,
                        color: kTeal,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          kTeal.withOpacity(0.18),
                          kTeal.withOpacity(0.02),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiddleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer split pie
        Expanded(flex: 3, child: _buildCustomerPie()),
        const SizedBox(width: 12),
        // Rating + complaints stacked
        Expanded(flex: 2, child: _buildRatingStack()),
      ],
    );
  }

  Widget _buildCustomerPie() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Split',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          const Text('By visit type',
              style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 16),
          SizedBox(
            height: 130,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 32,
                sections: _visitSplit
                    .map((seg) => PieChartSectionData(
                          value: seg.value,
                          color: seg.color,
                          radius: 36,
                          showTitle: false,
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Legend
          ..._visitSplit.map((seg) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: seg.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(seg.label,
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
                    const Spacer(),
                    Text(
                      '${seg.value.toInt()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildRatingStack() {
    return Column(
      children: [
        // Avg rating card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            children: [
              const Icon(LucideIcons.star, color: Colors.amber, size: 24),
              const SizedBox(height: 8),
              Text(
                _summary.avgRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Avg. Rating',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              // Star bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < _summary.avgRating.floor();
                  final half = !filled &&
                      i < _summary.avgRating &&
                      _summary.avgRating - i >= 0.5;
                  return Icon(
                    half
                        ? Icons.star_half_rounded
                        : filled
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 16,
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Complaints mini card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _summary.openComplaints > 0
                ? const Color(0xFFFFEBEB)
                : const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _summary.openComplaints > 0
                  ? Colors.red.withOpacity(0.3)
                  : kTeal.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                _summary.openComplaints > 0
                    ? LucideIcons.alertCircle
                    : LucideIcons.checkCircle,
                color: _summary.openComplaints > 0 ? Colors.red : kTeal,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                '${_summary.openComplaints}',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _summary.openComplaints > 0 ? Colors.red : kTeal,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Open\nComplaints',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color:
                      _summary.openComplaints > 0 ? Colors.red.shade400 : kTeal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopItems() {
    final maxCount =
        _topItems.map((e) => e.count).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: kTealLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(LucideIcons.award, color: kTeal, size: 16),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Top Performing Items',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text('By order count',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(_topItems.length, (i) {
            final item = _topItems[i];
            final barFraction = item.count / maxCount;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Rank badge
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: i == 0 ? const Color(0xFFFFF8E1) : kBackground,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: i == 0 ? Colors.amber.shade300 : kBorder,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color:
                                  i == 0 ? Colors.amber.shade700 : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        '${item.count} orders',
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹${_formatNumber(item.revenue)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: kTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: barFraction,
                      minHeight: 6,
                      backgroundColor: kBackground,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        i == 0 ? kPrimary : kTeal,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActivityStrip() {
    // Simulated hourly activity (0–100 intensity)
    final hours = [
      8,
      22,
      45,
      60,
      72,
      88,
      95,
      85,
      70,
      60,
      50,
      40,
      55,
      65,
      80,
      90,
      78,
      55,
      35,
      20,
      12,
      8,
      5,
      4,
    ];
    final labels = [
      '12a',
      '2a',
      '4a',
      '6a',
      '8a',
      '10a',
      '12p',
      '2p',
      '4p',
      '6p',
      '8p',
      '10p',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: kTealLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(LucideIcons.activity, color: kTeal, size: 16),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peak Activity Hours',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text('Busiest times of day',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Bar strip
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(hours.length, (i) {
              final intensity = hours[i] / 100;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300 + i * 20),
                        height: 48 * intensity + 4,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            kTealLight,
                            kPrimary,
                            intensity,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          // Hour labels (every 2 hours)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map((l) => Text(l,
                    style: const TextStyle(fontSize: 9, color: Colors.grey)))
                .toList(),
          ),
          const SizedBox(height: 12),
          // Peak label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.zap, size: 14, color: Colors.amber),
                const SizedBox(width: 8),
                const Text(
                  'Peak hour:',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 6),
                const Text(
                  '10 AM – 12 PM',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: kTealLight,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    '95% capacity',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: kTeal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintsBanner() {
    if (_summary.openComplaints == 0) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/complaint-screen');
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.alertTriangle,
                  color: Colors.red, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_summary.openComplaints} open complaint${_summary.openComplaints > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to review and resolve now',
                    style: TextStyle(fontSize: 12, color: Colors.red.shade400),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.red.shade400, size: 16),
          ],
        ),
      ),
    );
  }

  String _formatNumber(double value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(1)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toInt().toString();
  }

  String _formatCount(int value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toString();
  }
}

class _PieSegment {
  final String label;
  final double value;
  final Color color;
  const _PieSegment(this.label, this.value, this.color);
}
