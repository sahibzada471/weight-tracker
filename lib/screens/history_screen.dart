import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeightProvider>(context);
    final entries = provider.entries;

    return Scaffold(
      appBar: AppBar(title: const Text("Weight History")),
      body: entries.isEmpty
          ? const Center(child: Text("No entries yet"))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final displayWeight = provider.unitSystem == UnitSystem.metric 
                    ? entry.weight 
                    : entry.weight * 2.20462;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Dismissible(
                    key: Key(entry.id.toString()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(15)),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => provider.deleteEntry(entry.id!),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          _buildDateBox(entry.date),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "${displayWeight.toStringAsFixed(1)} ${provider.weightUnitLabel}",
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    const Spacer(),
                                    if (entry.note != null && entry.note!.isNotEmpty)
                                      const Icon(Icons.note_alt_outlined, size: 16, color: Colors.white70),
                                  ],
                                ),
                                if (entry.bodyFat != null || entry.muscleMass != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Row(
                                      children: [
                                        if (entry.bodyFat != null)
                                          _buildMiniChip("Fat: ${entry.bodyFat!.toStringAsFixed(1)}%", AppTheme.secondaryColor),
                                        if (entry.muscleMass != null)
                                          Padding(
                                            padding: const EdgeInsets.only(left: 8),
                                            child: _buildMiniChip("Muscle: ${entry.muscleMass!.toStringAsFixed(1)}", AppTheme.primaryColor),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildMiniChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDateBox(DateTime date) {
    final months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
    return Container(
      width: 50,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white.withAlpha(12), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(date.day.toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          Text(months[date.month - 1], style: const TextStyle(fontSize: 10, color: Colors.white60)),
        ],
      ),
    );
  }
}
