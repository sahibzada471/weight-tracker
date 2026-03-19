import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class AddEntryDialog extends StatefulWidget {
  const AddEntryDialog({super.key});

  @override
  State<AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<AddEntryDialog> {
  final _weightController = TextEditingController();
  final _fatController = TextEditingController();
  final _muscleController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _errorText;
  bool _showAdvanced = false;

  @override
  void dispose() {
    _weightController.dispose();
    _fatController.dispose();
    _muscleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeightProvider>(context);

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Log Metrics",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInputField(
              controller: _weightController,
              label: "Weight (${provider.weightUnitLabel})",
              icon: Icons.monitor_weight_outlined,
              hint: "0.0",
              errorText: _errorText,
            ),
            const SizedBox(height: 15),
            _buildDatePicker(context),
            const SizedBox(height: 15),
            TextButton.icon(
              onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
              icon: Icon(_showAdvanced ? Icons.expand_less : Icons.expand_more),
              label: Text(_showAdvanced ? "Hide Composition" : "Add Body Composition"),
              style: TextButton.styleFrom(foregroundColor: AppTheme.secondaryColor, padding: EdgeInsets.zero),
            ),
            if (_showAdvanced) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _fatController,
                      label: "Body Fat %",
                      icon: Icons.percent,
                      hint: "Opt",
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildInputField(
                      controller: _muscleController,
                      label: "Muscle",
                      icon: Icons.fitness_center,
                      hint: "Opt",
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 15),
            _buildInputField(
              controller: _noteController,
              label: "Notes",
              icon: Icons.notes,
              hint: "Progress note...",
              isLarge: true,
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () => _saveEntry(provider),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("SAVE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    String? errorText,
    bool isLarge = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controller,
            keyboardType: isLarge ? TextInputType.text : const TextInputType.numberWithOptions(decimal: true),
            maxLines: isLarge ? 2 : 1,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              icon: Icon(icon, color: AppTheme.primaryColor, size: 20),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
              border: InputBorder.none,
              errorText: errorText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() => _selectedDate = picked);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Date", style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 12),
                Text(
                  "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveEntry(WeightProvider provider) {
    final weight = double.tryParse(_weightController.text);
    if (weight == null) {
      setState(() => _errorText = "Invalid weight");
      return;
    }

    final fat = double.tryParse(_fatController.text);
    final muscle = double.tryParse(_muscleController.text);

    provider.addEntry(
      weight, 
      _selectedDate, 
      note: _noteController.text,
      fat: fat,
      muscle: muscle,
    );
    Navigator.pop(context);
  }
}
