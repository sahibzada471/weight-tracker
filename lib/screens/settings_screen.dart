import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _heightController;
  late TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<WeightProvider>(context, listen: false);
    _heightController = TextEditingController(text: provider.height.toString());
    _goalController = TextEditingController(text: provider.displayGoalWeight.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _heightController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Consumer<WeightProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle("Personal Info"),
                const SizedBox(height: 15),
                _buildSettingsCard(
                  title: "Height (${provider.heightUnitLabel})",
                  subtitle: "Used for BMI calculation",
                  icon: Icons.height,
                  child: TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.end,
                    decoration: const InputDecoration(border: InputBorder.none),
                    onSubmitted: (val) {
                      final h = double.tryParse(val);
                      if (h != null) provider.setHeight(h);
                    },
                  ),
                ),
                const SizedBox(height: 15),
                _buildSettingsCard(
                  title: "Goal Weight (${provider.weightUnitLabel})",
                  subtitle: "Target to track progress",
                  icon: Icons.flag_outlined,
                  child: TextField(
                    controller: _goalController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.end,
                    decoration: const InputDecoration(border: InputBorder.none),
                    onSubmitted: (val) {
                      final g = double.tryParse(val);
                      if (g != null) provider.setGoalWeight(g);
                    },
                  ),
                ),
                const SizedBox(height: 30),
                _buildSectionTitle("App Customization"),
                const SizedBox(height: 15),
                _buildSettingsCard(
                  title: "Unit System",
                  subtitle: provider.unitSystem == UnitSystem.metric ? "Metric (kg, cm)" : "Imperial (lbs, ft)",
                  icon: Icons.straighten,
                  child: Switch(
                    value: provider.unitSystem == UnitSystem.imperial,
                    onChanged: (val) {
                       provider.setUnitSystem(val ? UnitSystem.imperial : UnitSystem.metric);
                       _goalController.text = provider.displayGoalWeight.toStringAsFixed(1);
                    },
                  ),
                ),
                const SizedBox(height: 30),
                _buildSectionTitle("Data Management"),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: () => provider.exportToCsv(),
                  icon: const Icon(Icons.download),
                  label: const Text("Export History to CSV"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.cardColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          SizedBox(width: 80, child: child),
        ],
      ),
    );
  }
}
