import 'dart:math';
import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/API/helper.dart';
import 'package:fit_verse/screens/dev/profile_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String username = "";
  List<dynamic> _summaryRows = [];
  bool _loading = true;
  String _selectedFilter = 'Workout Trend';

  final List<String> filters = [
    'Workout Trend',
    'Meal Intake',
    'Reps Accuracy',
    'Exercise Breakdown'
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchSummary();
  }

  Future<void> _fetchUserProfile() async {
    final uid = await getFirebaseUid();
    if (uid == null) return;
    final response = await ApiService.fetchUserProfile(uid);
    if (response.status == "success" && response.data != null) {
      final data = response.data;
      setState(() {
        username = "${data['first_name']} ${data['last_name']}";
      });
    }
  }

  Future<void> _fetchSummary() async {
    final uid = await getFirebaseUid();
    if (uid == null) return;
    final response = await ApiService.fetchSummaryAnalytics(uid);
    if (response.status == "success" && response.data != null) {
      setState(() {
        _summaryRows = List.from(response.data.reversed);
        _loading = false;
      });
    } else {
      _snack(response.message, true);
      setState(() => _loading = false);
    }
  }

  Widget _buildScrollableLineChart() {
    if (_loading || _summaryRows.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    // Prepare chart data
    final spots = _summaryRows.asMap().entries.map((entry) {
      final i = entry.key;
      final day = entry.value;
      final exercises = List<Map<String, String>>.from(
          day['exercises'].map((e) => Map<String, String>.from(e)));
      final dietItems = List<Map<String, String>>.from(
          day['dietItems'].map((d) => Map<String, String>.from(d)));
      final y = _calculateY(exercises, dietItems);
      return FlSpot(i.toDouble(), y);
    }).toList();

    // Calculate chart bounds with safe defaults
    final maxYValue =
        spots.isEmpty ? 10.0 : (spots.map((s) => s.y).reduce(max) * 1.2);
    const minYValue = 0.0;
    final maxY =
        maxYValue == minYValue ? 10.0 : maxYValue; // Ensure non-zero range
    final safeHorizontalInterval =
        maxY / 4; // Will always be > 0 since maxY > 0

    final chartWidth =
        max(MediaQuery.of(context).size.width, _summaryRows.length * 80.0);

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Container(
        height: 220,
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFF222222),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: minYValue,
                  maxY: maxY,
                  maxX: spots.isEmpty ? 1 : (spots.length - 1).toDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: safeHorizontalInterval,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.white.withOpacity(0.1),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 30,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= _summaryRows.length) {
                            return const SizedBox();
                          }
                          final dateStr = _summaryRows[idx]['date'] ?? '';
                          final dayMonth = dateStr.split(',')[0];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              dayMonth,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: safeHorizontalInterval,
                        reservedSize: 40,
                        getTitlesWidget: (value, _) => Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.3,
                      color: Colors.orangeAccent,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: spots.length <=
                            20, // Only show dots if not too many points
                        getDotPainter: (spot, percent, barData, index) =>
                            FlDotCirclePainter(
                          radius: 3.r,
                          color: Colors.orangeAccent,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.orangeAccent.withOpacity(0.3),
                            Colors.orangeAccent.withOpacity(0.05),
                          ],
                          stops: const [0.1, 1.0],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterSelector() => Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          itemBuilder: (context, index) {
            final title = filters[index];
            final isSelected = _selectedFilter == title;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                label: Text(title),
                selected: isSelected,
                onSelected: (_) {
                  setState(() => _selectedFilter = title);
                },
                selectedColor: Colors.orange,
                backgroundColor: Colors.grey[200],
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 14,
                ),
              ),
            );
          },
        ),
      );

  double _calculateY(List<Map<String, String>> exercises,
      List<Map<String, String>> dietItems) {
    switch (_selectedFilter) {
      case 'Workout Trend':
        return exercises.fold(0.0, (sum, e) {
          final doneReps = int.tryParse(e['doneReps'] ?? '0') ?? 0;
          return sum + doneReps;
        });
      case 'Meal Intake':
        return dietItems.fold(0.0, (sum, d) {
          final calories = int.tryParse(d['calories'] ?? '0') ?? 0;
          return sum + calories;
        });
      case 'Reps Accuracy':
        final correct = exercises.fold(
            0, (sum, e) => sum + (int.tryParse(e['correct'] ?? '0') ?? 0));
        final done = exercises.fold(
            0, (sum, e) => sum + (int.tryParse(e['doneReps'] ?? '0') ?? 0));
        return done == 0 ? 0.0 : (correct / done * 100);
      case 'Exercise Breakdown':
        return exercises.length.toDouble();
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: white,
        elevation: 0,
        toolbarHeight: 0.15.sh,
        title: Padding(
          padding: EdgeInsets.only(left: 85.0.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning! 👋',
                style: GoogleFonts.poppins(
                  color: secondaryColor,
                  fontSize: const ResponsiveTextSize()
                      .getResponsiveTextSize(context, 12),
                ),
              ),
              Text(
                username,
                style: TextStyle(
                  color: black,
                  fontWeight: FontWeight.bold,
                  fontSize: const ResponsiveTextSize()
                      .getResponsiveTextSize(context, 20),
                ),
              ),
            ],
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () async {
              final uid = await getFirebaseUid();
              if (uid != null) {
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return UserProfileScreen(firebaseUid: uid);
                }));
              }
            },
            child: Padding(
              padding: EdgeInsets.only(right: 120.0.w),
              child: CircleAvatar(
                radius: 0.06.sw,
                foregroundImage: const AssetImage('assets/images/man.png'),
                backgroundColor: secondaryColor,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _summaryRows.isEmpty
              ? Center(
                  child: Text("No summary data available",
                      style: TextStyle(fontSize: 16.sp)))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _filterSelector(),
                          _buildScrollableLineChart(),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6, right: 6),
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: _summaryRows.length,
                          itemBuilder: (context, i) {
                            final day = _summaryRows[i];
                            final exercises = List<Map<String, String>>.from(
                                day['exercises']
                                    .map((e) => Map<String, String>.from(e)));
                            final dietItems = List<Map<String, String>>.from(
                                day['dietItems']
                                    .map((d) => Map<String, String>.from(d)));

                            return _historyTile(
                              date: day['date'],
                              exercises: exercises,
                              dietItems: dietItems,
                              type: "AI Plan",
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  void _snack(String msg, bool err) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: err ? Colors.red : Colors.green,
      ));

  Widget _historyTile({
    required String date,
    required List<Map<String, String>> exercises,
    required List<Map<String, String>> dietItems,
    required String type,
  }) {
    const Color lightBlack = Color(0xFF2A2A2A);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: lightBlack,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: Icons.calendar_today,
            title: 'Date: $date',
            iconColor: Colors.white,
            textColor: Colors.white,
            isFooter: false,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Exercise'),
                ..._buildItemsList(exercises, isExercise: true),
                SizedBox(height: 16.h),
                _buildSectionTitle('Diet'),
                ..._buildItemsList(dietItems, isExercise: false),
              ],
            ),
          ),
          _buildSectionHeader(
            icon: Icons.fitness_center_outlined,
            title: 'Plan Type: $type',
            iconColor: Colors.blue,
            textColor: Colors.blue,
            isFooter: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color textColor,
    required bool isFooter,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: isFooter
            ? const BorderRadius.vertical(bottom: Radius.circular(20))
            : const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          SizedBox(width: 8.w),
          Text(title, style: TextStyle(color: textColor, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  List<Widget> _buildItemsList(List<Map<String, String>> items,
      {required bool isExercise}) {
    return items
        .map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      item['doneReps'] == 0
                          ? const Icon(Icons.cancel,
                              color: Colors.red, size: 18)
                          : const Icon(Icons.check,
                              color: Colors.green, size: 18),
                      Text(' ${item['name'] ?? 'Unknown'}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  if (isExercise) ...[
                    _detailRow('Actual Reps:', item['actualReps'] ?? '0'),
                    _detailRow('Done Reps:', item['doneReps'] ?? '0'),
                    _detailRow('Correct:', item['correct'] ?? '0'),
                    _detailRow('Incorrect:', item['incorrect'] ?? '0'),
                  ] else
                    _detailRow('Calories Burned:', item['calories'] ?? '0'),
                ],
              ),
            ))
        .toList();
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w),
      child: Row(
        children: [
          SizedBox(width: 66.w),
          const Icon(Icons.arrow_right_rounded, color: Colors.white, size: 14),
          Text(' $label $value',
              style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
