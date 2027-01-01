// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/run_entry.dart';
import 'package:resolve/repository/run_entry_repository.dart';
import 'package:resolve/view/run_entry/run_theme.dart';
import 'package:resolve/view/run_entry/widgets/run_entry_tile.dart';

class RunEntryScreen extends StatefulWidget {
  const RunEntryScreen({super.key});

  @override
  State<RunEntryScreen> createState() => _RunEntryScreenState();
}

class _RunEntryScreenState extends State<RunEntryScreen> {
  final _distanceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _inclineCtrl = TextEditingController();
  final _paceCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();

  String _type = 'Manual';
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String? _error;
  late List<RunEntry> _entries = RunEntryRepository.getAll();

  @override
  void dispose() {
    _distanceCtrl.dispose();
    _durationCtrl.dispose();
    _inclineCtrl.dispose();
    _paceCtrl.dispose();
    _caloriesCtrl.dispose();
    super.dispose();
  }

  double get _distance => double.tryParse(_distanceCtrl.text.trim()) ?? 0;
  double get _minutes => double.tryParse(_durationCtrl.text.trim()) ?? 0;
  int get _seconds => (_minutes * 60).round();
  double get _incline => _type == 'Treadmill'
      ? (double.tryParse(_inclineCtrl.text.trim()) ?? 0)
      : 0;
  double? get _paceInput => double.tryParse(_paceCtrl.text.trim());
  int? get _caloriesInput => int.tryParse(_caloriesCtrl.text.trim());

  DateTime get _dateTime => DateTime(
    _date.year,
    _date.month,
    _date.day,
    _time.hour,
    _time.minute,
  );

  RunEntry _build(String id) => RunEntry(
    id: id,
    type: _type,
    date: _dateTime,
    distanceKm: _distance,
    durationSeconds: _seconds,
    incline: _incline,
    paceOverride: _paceInput,
    caloriesOverride: _caloriesInput,
  );

  String get _dateText {
    final d = _date.day.toString().padLeft(2, '0');
    final m = _date.month.toString().padLeft(2, '0');
    return '$d/$m/${_date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _clearFields() {
    _distanceCtrl.clear();
    _durationCtrl.clear();
    _inclineCtrl.clear();
    _paceCtrl.clear();
    _caloriesCtrl.clear();
  }

  void _reset() {
    _clearFields();
    setState(() {
      _error = null;
      _date = DateTime.now();
      _time = TimeOfDay.now();
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (_distance <= 0 || _seconds <= 0) {
      setState(() => _error = 'Enter a distance and duration greater than 0.');
      return;
    }
    RunEntryRepository.add(
      _build(DateTime.now().millisecondsSinceEpoch.toString()),
    );
    _clearFields();
    setState(() {
      _error = null;
      _entries = RunEntryRepository.getAll();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Run saved')),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [RunTheme.primary, RunTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'LOG YOUR RUN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Track Your Run',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Small steps. Big progress.',
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            height: 76,
            width: 76,
            decoration: const BoxDecoration(
              color: Color(0x26FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_run,
              size: 42,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeCard(String type, String label, IconData icon) {
    final selected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? RunTheme.soft : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? RunTheme.primary : RunTheme.border,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: selected ? RunTheme.primary : RunTheme.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: selected ? Colors.white : RunTheme.primary,
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: selected ? RunTheme.primary : RunTheme.border,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: RunTheme.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String hint,
      TextEditingController controller,
      String unit,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RunTheme.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: RunTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: RunTheme.text,
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() => _error = null),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: RunTheme.text,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle:
                    const TextStyle(color: RunTheme.muted, fontSize: 14),
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ],
            ),
          ),
          Text(unit, style: const TextStyle(color: RunTheme.muted)),
        ],
      ),
    );
  }

  Widget _dateTimeTile(
      IconData icon,
      String label,
      String value,
      VoidCallback onTap,
      ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: RunTheme.background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: RunTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RunTheme.muted,
                      ),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: RunTheme.text,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: RunTheme.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary() {
    final ready = _distance > 0 && _seconds > 0;
    final p = _build('preview');
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: RunTheme.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            children: [
              const Icon(Icons.speed, size: 18, color: RunTheme.primary),
              const SizedBox(width: 6),
              Text(
                ready ? p.paceLabel : 'Pace --',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: RunTheme.text,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.local_fire_department,
                  size: 18, color: RunTheme.primary),
              const SizedBox(width: 6),
              Text(
                ready ? '~${p.calories} kcal' : 'kcal --',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: RunTheme.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RunTheme.background,
      appBar: AppBar(
        backgroundColor: RunTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: RunTheme.text),
        title: const Text(
          'Log a Run',
          style: TextStyle(
            color: RunTheme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _hero(),
          const SizedBox(height: 16),
          Row(
            children: [
              _modeCard('Manual', 'Manual Run', Icons.edit_outlined),
              const SizedBox(width: 12),
              _modeCard('Treadmill', 'Treadmill Run', Icons.speed),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: RunTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bar_chart, color: RunTheme.primary),
                    const SizedBox(width: 8),
                    const Text(
                      'Run Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: RunTheme.text,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _reset,
                      child: const Row(
                        children: [
                          Icon(Icons.refresh,
                              size: 16, color: RunTheme.primary),
                          SizedBox(width: 4),
                          Text(
                            'Reset',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: RunTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _detailRow(Icons.place_outlined, 'Distance',
                    'Enter distance', _distanceCtrl, 'km'),
                _detailRow(Icons.timer_outlined, 'Duration',
                    'Enter duration', _durationCtrl, 'min'),
                if (_type == 'Treadmill')
                  _detailRow(Icons.trending_up, 'Incline', 'Enter incline',
                      _inclineCtrl, '%'),
                _detailRow(Icons.speed, 'Pace (optional)', 'Auto',
                    _paceCtrl, 'min/km'),
                _detailRow(Icons.local_fire_department,
                    'Calories (optional)', 'Auto', _caloriesCtrl, 'kcal'),
                Row(
                  children: [
                    _dateTimeTile(Icons.calendar_today_outlined, 'Date',
                        _dateText, _pickDate),
                    const SizedBox(width: 10),
                    _dateTimeTile(Icons.access_time, 'Time',
                        _time.format(context), _pickTime),
                  ],
                ),
                _summary(),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: RunTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _save,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions_run),
                  SizedBox(width: 8),
                  Text(
                    'Save Run',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent runs',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: RunTheme.text,
            ),
          ),
          const SizedBox(height: 12),
          ..._entries.map((e) => RunEntryTile(entry: e)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}