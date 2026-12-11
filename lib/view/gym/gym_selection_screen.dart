// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';

class GymSelectionScreen extends StatefulWidget {
  const GymSelectionScreen({super.key});

  @override
  State<GymSelectionScreen> createState() => _GymSelectionScreenState();
}

class _GymSelectionScreenState extends State<GymSelectionScreen> {
  // 'gym', 'home' or 'outdoor'
  String? _mode;
  String? _selectedGym;

  // Sample data for now
  final List<Map<String, String>> _gyms = const [
    {'name': 'Fitness Point Gym', 'info': 'Open 5 AM - 9 PM'},
    {'name': 'Evolve Fitness', 'info': 'Open 6 AM - 8 PM'},
    {'name': 'Wave Health Club', 'info': 'Open 24 hours'},
    {'name': 'IFit Nepal', 'info': 'Open 5 AM - 10 PM'},
  ];

  bool get _canContinue =>
      _mode == 'home' ||
          _mode == 'outdoor' ||
          (_mode == 'gym' && _selectedGym != null);

  Widget _modeCard(String value, IconData icon, String title, String sub) {
    final selected = _mode == value;
    return GestureDetector(
      onTap: () => setState(() => _mode = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.border,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected ? AppColors.teal : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 28, color: AppColors.dark),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark)),
                  Text(sub, style: const TextStyle(color: AppColors.slate)),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.dark),
          ],
        ),
      ),
    );
  }

  void _onContinue() {
    final choice = _mode == 'gym' ? _selectedGym : _mode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selected: $choice')),
    );
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.dark),
        title: const Text('Where do you train?',
            style: TextStyle(
                color: AppColors.dark, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose your training place',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark)),
            const SizedBox(height: 16),
            _modeCard('gym', Icons.fitness_center, 'Gym',
                'Pick a gym near you'),
            _modeCard('home', Icons.home_outlined, 'Home',
                'No equipment needed'),
            _modeCard('outdoor', Icons.park_outlined, 'Outdoor',
                'Park, track or open space'),
            if (_mode == 'gym') ...[
              const SizedBox(height: 8),
              const Text('Select a gym',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark)),
              Expanded(
                child: ListView(
                  children: _gyms.map((g) {
                    return RadioListTile<String>(
                      value: g['name']!,
                      groupValue: _selectedGym,
                      activeColor: AppColors.dark,
                      title: Text(g['name']!,
                          style: const TextStyle(color: AppColors.dark)),
                      subtitle: Text(g['info']!,
                          style: const TextStyle(color: AppColors.slate)),
                      secondary: const Icon(Icons.location_on_outlined,
                          color: AppColors.slate),
                      onChanged: (v) => setState(() => _selectedGym = v),
                    );
                  }).toList(),
                ),
              ),
            ] else
              const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  disabledForegroundColor: AppColors.slate,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _canContinue ? _onContinue : null,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}




