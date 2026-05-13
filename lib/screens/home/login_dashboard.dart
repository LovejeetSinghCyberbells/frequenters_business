import 'package:business_app/screens/collaboration/collaboration_list_screen.dart';
import 'package:business_app/screens/contest/createContest.dart';
import 'package:business_app/screens/offers/createOffer.dart';
import 'package:business_app/screens/events/eventsList.dart';
import 'package:business_app/screens/profile/profile.dart';
import 'package:business_app/screens/chat/chat_list_screen.dart';
import 'package:business_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/dashboard_data.dart';
import '../../utils/auth_service.dart';
import '../checkin/scanner_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  bool isWeekly = true;
  int _selectedIndex = 0;
  DashboardData? _dashboardData;
  bool _isLoading = true;

  String selectedPeriod = 'Weekly';
  final List<String> _periods = ['Weekly', 'Monthly', 'Quarterly', 'Yearly'];
  Map<String, dynamic> get _chartConfig {
    switch (selectedPeriod) {
      case 'Monthly':
        return {
          'solidSpots': [
            FlSpot(0, 320),
            FlSpot(1, 410),
            FlSpot(2, 280),
          ],
          'dashedSpots': [FlSpot(2, 280), FlSpot(3, 320)],
          'maxX': 3.0,
          'maxY': 500.0,
          'yInterval': 100.0,
          'yMax': 500.0,
          'highlightX': 2.0,
          'highlightLabel': '\$280',
          'labels': ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
        };
      case 'Quarterly':
        return {
          'solidSpots': [
            FlSpot(0, 1200),
            FlSpot(1, 1800),
            FlSpot(2, 900),
          ],
          'dashedSpots': [FlSpot(2, 900), FlSpot(3, 1200)],
          'maxX': 3.0,
          'maxY': 2500.0,
          'yInterval': 500.0,
          'yMax': 2500.0,
          'highlightX': 2.0,
          'highlightLabel': '\$900',
          'labels': ['Q1', 'Q2', 'Q3', 'Q4'],
        };
      case 'Yearly':
        return {
          'solidSpots': [
            FlSpot(0, 3000),
            FlSpot(1, 4200),
            FlSpot(2, 3800),
            FlSpot(3, 5500),
            FlSpot(4, 4800),
            FlSpot(5, 6000),
            FlSpot(6, 3000),
            FlSpot(7, 4600),
          ],
          'dashedSpots': [
            FlSpot(7, 4600),
            FlSpot(8, 4800),
            FlSpot(9, 4200),
            FlSpot(10, 4500),
            FlSpot(11, 5000),
          ],
          'maxX': 11.0,
          'maxY': 8000.0,
          'yInterval': 2000.0,
          'yMax': 8000.0,
          'highlightX': 7.0,
          'highlightLabel': '\$4.6K',
          'labels': [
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
      default:
        return {
          'solidSpots': [
            FlSpot(0, 410),
            FlSpot(1, 330),
            FlSpot(2, 440),
            FlSpot(3, 380),
            FlSpot(4, 285),
          ],
          'dashedSpots': [
            FlSpot(4, 285),
            FlSpot(5, 320),
            FlSpot(6, 366),
          ],
          'maxX': 6.0,
          'maxY': 500.0,
          'yInterval': 100.0,
          'yMax': 500.0,
          'highlightX': 4.0,
          'highlightLabel': '\$285',
          'labels': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await AuthService.getAuthToken();
      if (token == null) {
        debugPrint('No auth token found');
        _isLoading = false;
        throw Exception('Authentication token not found');
      }
      debugPrint('Auth token retrieved successfully');

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/business/dashboard'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('Dashboard API Response Status: ${response.statusCode}');
      debugPrint('Dashboard API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        debugPrint('Decoded response data: $responseData');

        final dashboardData = responseData is Map<String, dynamic>
            ? (responseData['data'] ?? responseData)
            : responseData;

        debugPrint('Dashboard data before parsing: $dashboardData');
        debugPrint('Business ID in response: ${dashboardData['business_id']}');

        if (dashboardData != null) {
          final prefs = await SharedPreferences.getInstance();
          final businessId = dashboardData['business_id'];
          if (businessId != null) {
            await prefs.setInt('business_id', businessId);
            debugPrint('Stored business ID in SharedPreferences: $businessId');
          }

          setState(() {
            _dashboardData = DashboardData.fromJson(dashboardData);
            debugPrint(
                'Parsed dashboard data - Business ID: ${_dashboardData?.businessId}');
            _isLoading = false;
          });
        } else {
          debugPrint('Dashboard data is null');
          throw Exception('Invalid data format received from server');
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized access - clearing auth data');
        await AuthService.clearAuthData();
        if (mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login-screen', (route) => false);
        }
        throw Exception('Session expired. Please login again.');
      } else {
        debugPrint('Error response from server: ${response.body}');
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ??
            'Failed to load dashboard data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching dashboard data: $e');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _dashboardData = DashboardData.empty();
        debugPrint(
            'Set empty dashboard data with business ID: ${_dashboardData?.businessId}');
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: _fetchDashboardData,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF005B71),
        elevation: 0,
        title: const Text(
          'Dashboard (Version 1.0)',
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(LucideIcons.user, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.bellRing, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications-screen', arguments: {
                'businessId': 147,
              });
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(children: [
              SafeArea(
                child: RefreshIndicator(
                  onRefresh: _fetchDashboardData,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          _buildTopCards(),
                          const SizedBox(height: 16),
                          _buildCustomerVisits(),
                          const SizedBox(height: 16),
                          _buildRevenueTrends(),
                          const SizedBox(height: 16),
                          _buildRecentCustomers(),
                          const SizedBox(height: 24),
                          _buildCustomerComplaints(),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildFooterNavigation()),
            ]),
    );
  }

  Widget _buildTopCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoCard(
              title: 'Total Check-Ins',
              value: 'Today: ${_dashboardData?.todayCheckins ?? 0}',
              color: Colors.blue,
              borderRadius: 10,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCard(
              title: 'Total Reward Claims',
              value: 'Today: ${_dashboardData?.todayRewardClaims ?? 0}',
              color: Colors.blue,
              borderRadius: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    required Color color,
    double borderRadius = 8,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color.fromARGB(255, 47, 109, 136),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerVisits() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: constraints.maxWidth,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Active Customers',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF2F6D88),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total Active: ${(_dashboardData?.activeCustomers.weekly ?? 0) + (_dashboardData?.activeCustomers.monthly ?? 0)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 70,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildToggleButton('Weekly', true),
                      const SizedBox(height: 8),
                      _buildVisitCount(
                          '${_dashboardData?.activeCustomers.weekly ?? 0}'),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 70,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildToggleButton('Monthly', false),
                      const SizedBox(height: 8),
                      _buildVisitCount(
                          '${_dashboardData?.activeCustomers.monthly ?? 0}'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2F6D88),
          width: 1,
        ),
        color: isActive ? const Color(0xFF2F6D88) : Colors.white,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: isActive ? Colors.white : const Color(0xFF2F6D88),
        ),
      ),
    );
  }

  Widget _buildVisitCount(String count) {
    return Text(
      count,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFooterNavigation() {
    return Container(
      height: 80, // Adjusted height to accommodate the background image
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/login-footer.png'),
          fit: BoxFit.cover, // Ensures the image covers the entire footer
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            Image.asset(
              'assets/images/contest.png',
              color: Colors.white,
              height: 24,
            ),
            'Contest',
            0,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        CreateContestScreen()), // <-- Your screen here
              );
            },
          ),
          _buildNavItem(
            Image.asset(
              'assets/images/event.png',
              color: Colors.white, // optional: if you want to tint the image
              height: 24,
            ),
            'Event',
            1,
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          // EventDetailsScreen()), // <-- Your screen here
                          EventsListScreen()));
            },
          ),
          _buildNavItem(
            LucideIcons.qrCode,
            '',
            2,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ScannerScreen(),
                ),
              );
            },
            iconSize: 30,
            iconColor: Colors.white,
            isCenter: true,
          ),
          _buildNavItem(
            Image.asset(
              'assets/images/collab.png',
              color: Colors.white, // optional: if you want to tint the image
              height: 24,
            ),
            'Collab',
            3,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        CollaborationListScreen()), // <-- Your screen here
              );
            },
          ),
          _buildNavItem(
            Image.asset(
              'assets/images/messages.png',
              color: Colors.white, // optional: if you want to tint the image
              height: 24,
            ),
            'Messages',
            4,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChatListScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    dynamic icon, // IconData or Image widget
    String label,
    int index, {
    double iconSize = 18,
    Color iconColor = Colors.white,
    bool isCenter = false,
    VoidCallback? onTap, // <--- new
  }) {
    bool isSelected = _selectedIndex == index;

    Widget iconWidget = icon is IconData
        ? Icon(icon,
            size: iconSize, color: isSelected ? Colors.white : Colors.white70)
        : SizedBox(
            height: iconSize + 10,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                isSelected ? Colors.white : Colors.white70,
                BlendMode.srcIn,
              ),
              child: icon,
            ),
          );

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });

        if (onTap != null) {
          onTap(); // Call the navigation or any custom action
        }
      },
      child: isCenter
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: Offset(0, -8),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2D6E82),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: icon is IconData
                        ? Icon(icon, size: 24, color: Colors.white)
                        : SizedBox(height: 24, child: icon),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: iconWidget,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRevenueTrends() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue Trends',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Approximate Weekly Earnings',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (_) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._periods.map((period) => ListTile(
                              title: Text(
                                period,
                                style: TextStyle(
                                  color: selectedPeriod == period
                                      ? Colors.teal.shade700
                                      : Colors.black,
                                  fontWeight: selectedPeriod == period
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              trailing: selectedPeriod == period
                                  ? Icon(Icons.check,
                                      color: Colors.teal.shade700)
                                  : null,
                              onTap: () {
                                setState(() => selectedPeriod = period);
                                Navigator.pop(context);
                              },
                            )),
                        const SizedBox(height: 16),
                      ],
                    ),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.teal.shade700),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedPeriod,
                        style: TextStyle(
                          color: Colors.teal.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.teal.shade700,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 30),
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                // Padding(
                //   padding: const EdgeInsets.only(top: 10),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       // Y-axis labels
                //       ...['\$500', '\$400', '\$300', '\$200', '\$100', '\$0']
                //           .map((label) => Expanded(
                //                 child: Align(
                //                   alignment: Alignment.centerLeft,
                //                   child: Text(
                //                     label,
                //                     style: TextStyle(
                //                       color: Colors.grey,
                //                       fontSize: 14,
                //                     ),
                //                   ),
                //                 ),
                //               ))
                //           .toList(),
                //     ],
                //   ),
                // ),

                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 10),
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: _chartConfig['yInterval'],
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            interval: 1,
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              const style =
                                  TextStyle(color: Colors.grey, fontSize: 12);
                              final labels =
                                  _chartConfig['labels'] as List<String>;
                              final idx = value.toInt();
                              if (idx < 0 || idx >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Text(labels[idx], style: style);
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: _chartConfig['yInterval'],
                            reservedSize: 50,
                            getTitlesWidget: (value, meta) {
                              if (value > _chartConfig['yMax']) {
                                return const SizedBox.shrink();
                              }
                              String label;
                              if (value >= 1000) {
                                label =
                                    '\$${(value / 1000).toStringAsFixed(0)}K';
                              } else {
                                label = '\$${value.toInt()}';
                              }
                              return Text(
                                label,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              );
                            },
                          ),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: _chartConfig['maxX'],
                      minY: 0,
                      maxY: _chartConfig['maxY'],
                      lineBarsData: [
                        LineChartBarData(
                          spots: List<FlSpot>.from(
                              _chartConfig['solidSpots']), // 👈 changed
                          isCurved: true,
                          color: Colors.teal.shade700,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            checkToShowDot: (spot, barData) =>
                                spot.x == _chartConfig['highlightX'],
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 8,
                                color: Colors.teal.shade700,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            },
                          ),

                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                Colors.teal.shade200.withOpacity(0.3),
                                Colors.teal.shade100.withOpacity(0.1),
                              ],
                              stops: const [0.5, 1.0],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        LineChartBarData(
                          spots: List<FlSpot>.from(_chartConfig['dashedSpots']),
                          isCurved: true,
                          color: Colors.teal.shade700,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dashArray: [6, 4], // 👈 makes it dashed
                          dotData: FlDotData(show: false),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  top: 40,
                  left: MediaQuery.of(context).size.width * 0.5 - 80,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _chartConfig['highlightLabel'],
                      style: TextStyle(
                        color: Colors.teal.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const CreateOfferScreen()),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Add New Offer\nfrom Here',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.teal.shade700,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.teal.shade700,
                              shape: BoxShape.circle,
                            ),
                            // padding: const EdgeInsets.all(8),
                            child: Icon(
                              LucideIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    )),
              ),

              SizedBox(width: 12), // or wrap entire row in Padding if preferred

              Expanded(
                child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/offer-list');
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'List of Current\nOffers',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.teal.shade700,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.teal.shade700,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.arrowRight,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    )),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildOfferButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CreateOfferScreen()),
                );
              },
              icon: Icon(LucideIcons.plus),
              label: Text('Add New Offer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(LucideIcons.arrowRight),
              label: Text('List of Deals'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentCustomers() {
    final recentCustomers = _dashboardData?.recentActiveCustomers ?? [];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Active Customer List',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (recentCustomers.isEmpty)
            const Center(
              child: Text('No recent customers'),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentCustomers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final customer = recentCustomers[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6E5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: customer.profileImage != null
                            ? Image.network(
                                customer.profileImage!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person,
                                        color: Color(0xFF2F6D88)),
                              )
                            : const Icon(Icons.person,
                                color: Color(0xFF2F6D88)),
                      ),
                    ),
                    title: Text(
                      customer.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      customer.date,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: Text(
                      customer.time,
                      style: const TextStyle(
                        color: Color(0xFF2F6D88),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerComplaints() {
    final complaints = _dashboardData?.openComplaintsLast30Days ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Complaints',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Details from 1 March - 1 April (Last 30 days)',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, '/complaint-screen');
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    '$complaints',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Open Complaints, Please resolve now',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.red[700],
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
