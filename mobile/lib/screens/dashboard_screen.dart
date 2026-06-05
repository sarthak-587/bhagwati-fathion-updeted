import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _dashboardData;
  late String _currentDateStr;

  @override
  void initState() {
    super.initState();
    _currentDateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _dashboardData = ApiService.getDashboardStats(_currentDateStr);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        _refreshData();
      },
      child: FutureBuilder<Map<String, dynamic>>(
        future: _dashboardData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load dashboard',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _refreshData,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data available'));
          }

          final data = snapshot.data!;
          final today = data['today'] as Map<String, dynamic>? ?? {};
          final dailyList = data['daily'] as List? ?? [];
          final monthlyList = data['monthly'] as List? ?? [];

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header overview text
                Text(
                  'Live statistics and overview of embroidery machine production logs.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 20),

                // 2x2 grid of stat cards
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.4,
                  children: [
                    _buildStatCard(
                      context: context,
                      title: "Today's Stitches",
                      value: NumberFormat.decimalPattern().format(today['total_stitches'] ?? 0),
                      icon: Icons.grain,
                      color: Colors.indigo,
                    ),
                    _buildStatCard(
                      context: context,
                      title: "Today's Frames",
                      value: NumberFormat.decimalPattern().format(today['total_frames'] ?? 0),
                      icon: Icons.layers,
                      color: Colors.blue,
                    ),
                    _buildStatCard(
                      context: context,
                      title: "Today's Entries",
                      value: NumberFormat.decimalPattern().format(today['entries_count'] ?? 0),
                      icon: Icons.description,
                      color: Colors.emerald,
                    ),
                    _buildStatCard(
                      context: context,
                      title: "Broken Threads",
                      value: NumberFormat.decimalPattern().format(today['broken_threads'] ?? 0),
                      icon: Icons.favorite,
                      color: Colors.rose,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Daily Production Section
                _buildChartCard(
                  context: context,
                  title: 'Daily Production (Stitches)',
                  subtitle: 'Trend of total production runs logged per day',
                  chart: _buildDailyStitchesChart(dailyList, theme),
                ),
                const SizedBox(height: 16),

                // Monthly Production Section
                _buildChartCard(
                  context: context,
                  title: 'Monthly Aggregated Production',
                  subtitle: 'Stitches count grouped by calendar month',
                  chart: _buildMonthlyStitchesChart(monthlyList, theme),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.between,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Icon(icon, color: color, size: 22),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
              const SizedBox(height: 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Widget chart,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: chart,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyStitchesChart(List dailyList, ThemeData theme) {
    if (dailyList.isEmpty) {
      return const Center(child: Text('No daily logs recorded yet.'));
    }

    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    List<FlSpot> spots = [];
    List<String> dates = [];

    for (int i = 0; i < dailyList.length; i++) {
      final item = dailyList[i];
      final stitches = (item['stitches'] ?? 0) as num;
      spots.add(FlSpot(i.toDouble(), stitches.toDouble()));
      
      // format YYYY-MM-DD to MM-DD for x-axis
      String dateStr = item['date'] ?? '';
      if (dateStr.length >= 10) {
        dates.add(dateStr.substring(5)); // e.g. 06-05
      } else {
        dates.add(dateStr);
      }
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: theme.dividerColor.withOpacity(0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: (dailyList.length / 4).clamp(1.0, 100.0),
              getTitlesWidget: (value, meta) {
                int idx = value.toInt();
                if (idx >= 0 && idx < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      dates[idx],
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 9),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (value, meta) {
                if (value == meta.max || value == meta.min) return const SizedBox();
                // Format large values, e.g. 100k
                String formatted = '';
                if (value >= 1000000) {
                  formatted = '${(value / 1000000).toStringAsFixed(1)}M';
                } else if (value >= 1000) {
                  formatted = '${(value / 1000).toStringAsFixed(0)}k';
                } else {
                  formatted = value.toStringAsFixed(0);
                }
                return Text(
                  formatted,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 9),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: primaryColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: dailyList.length <= 10,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: primaryColor,
                strokeWidth: 1.5,
                strokeColor: theme.cardColor,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  primaryColor.withOpacity(0.3),
                  primaryColor.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStitchesChart(List monthlyList, ThemeData theme) {
    if (monthlyList.isEmpty) {
      return const Center(child: Text('No monthly logs recorded yet.'));
    }

    final primaryColor = theme.colorScheme.secondary;

    List<BarChartGroupData> barGroups = [];
    List<String> months = [];

    for (int i = 0; i < monthlyList.length; i++) {
      final item = monthlyList[i];
      final stitches = (item['stitches'] ?? 0) as num;
      
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: stitches.toDouble(),
              color: primaryColor,
              width: 16,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ],
        ),
      );

      months.add(item['month'] ?? '');
    }

    return BarChart(
      BarChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: theme.dividerColor.withOpacity(0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                int idx = value.toInt();
                if (idx >= 0 && idx < months.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      months[idx],
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 9),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (value, meta) {
                if (value == meta.max || value == meta.min) return const SizedBox();
                String formatted = '';
                if (value >= 1000000) {
                  formatted = '${(value / 1000000).toStringAsFixed(1)}M';
                } else if (value >= 1000) {
                  formatted = '${(value / 1000).toStringAsFixed(0)}k';
                } else {
                  formatted = value.toStringAsFixed(0);
                }
                return Text(
                  formatted,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 9),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
    );
  }
}
