import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/weight_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/add_entry_dialog.dart';
import 'settings_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<WeightProvider>(
        builder: (context, provider, child) {
          if (!provider.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.backgroundColor, const Color(0xFF1A1A2E)],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 25),
                    _buildInsightsCarousel(provider),
                    const SizedBox(height: 25),
                    _buildMainOverview(provider),
                    const SizedBox(height: 25),
                    _buildCompositionSection(provider),
                    const SizedBox(height: 25),
                    _buildChartSection(provider),
                    const SizedBox(height: 25),
                    _buildTrendsSection(provider),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEntry(context),
        label: const Text("Log Metrics"),
        icon: const Icon(Icons.add),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Body Metrics",
              style: TextStyle(fontSize: 14, color: Colors.white.withAlpha(153), letterSpacing: 1.2),
            ),
            const Text(
              "Wellness Flow",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
              icon: const Icon(Icons.history, color: Colors.white70),
            ),
            IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
              icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsightsCarousel(WeightProvider provider) {
    final insights = provider.healthInsights;
    if (insights.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: PageView.builder(
        itemCount: insights.length,
        itemBuilder: (context, index) {
          return GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: AppTheme.secondaryColor, size: 28),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    insights[index],
                    style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainOverview(WeightProvider provider) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem("Current Weight", "${provider.displayCurrentWeight.toStringAsFixed(1)} ${provider.weightUnitLabel}", Icons.monitor_weight),
              _buildStatItem("BMI", provider.bmi.toStringAsFixed(1), Icons.speed, subtitle: provider.bmiStatus),
            ],
          ),
          const SizedBox(height: 25),
          const Divider(color: Colors.white10),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Goal: ${provider.displayGoalWeight.toStringAsFixed(1)} ${provider.weightUnitLabel}", style: const TextStyle(color: Colors.white70)),
              Text("${(provider.progressToGoal * 100).toInt()}% Complete", style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.progressToGoal,
              backgroundColor: Colors.white.withAlpha(12),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompositionSection(WeightProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildSmallMetricCard(
            "Body Fat",
            provider.currentFat > 0 ? "${provider.currentFat.toStringAsFixed(1)}%" : "--",
            Icons.percent,
            AppTheme.secondaryColor,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _buildSmallMetricCard(
            "Muscle Mass",
            provider.currentMuscle > 0 ? "${provider.currentMuscle.toStringAsFixed(1)} ${provider.weightUnitLabel}" : "--",
            Icons.fitness_center,
            AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSmallMetricCard(String title, String value, IconData icon, Color color) {
    return GlassContainer(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color.withAlpha(204), size: 20),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildChartSection(WeightProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Weight Progress", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        GlassContainer(
          height: 200,
          padding: const EdgeInsets.only(top: 25, right: 20, bottom: 10),
          child: provider.entries.isEmpty 
              ? const Center(child: Text("Log your first weight to see progress!"))
              : LineChart(_buildLineChartData(provider)),
        ),
      ],
    );
  }

  Widget _buildTrendsSection(WeightProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Last 7 Days", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: _buildTrendCard("Weekly Change", provider.weeklyChange, provider.weightUnitLabel)),
            const SizedBox(width: 15),
            Expanded(child: _buildTrendCard("Lowest Record", provider.allTimeLow, provider.weightUnitLabel, isWeight: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {String? subtitle}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white.withAlpha(12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: AppTheme.primaryColor, size: 24),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (subtitle != null) Text(subtitle, style: const TextStyle(color: AppTheme.secondaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildTrendCard(String title, double value, String unit, {bool isWeight = false}) {
    bool isNegative = value < 0;
    return GlassContainer(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: [
              if (!isWeight) Icon(isNegative ? Icons.trending_down : Icons.trending_up, color: isNegative ? Colors.greenAccent : Colors.redAccent, size: 16),
              if (!isWeight) const SizedBox(width: 5),
              Text(
                "${value.abs().toStringAsFixed(1)} $unit",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  LineChartData _buildLineChartData(WeightProvider provider) {
    List<FlSpot> spots = [];
    final entries = provider.entries.reversed.toList();
    for (int i = 0; i < entries.length; i++) {
      spots.add(FlSpot(i.toDouble(), entries[i].weight));
    }

    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppTheme.primaryColor,
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AppTheme.primaryColor.withAlpha(25),
          ),
        ),
      ],
    );
  }

  void _showAddEntry(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const Dialog(
        backgroundColor: Colors.transparent,
        child: AddEntryDialog(),
      ),
    );
  }
}
