import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const ReminderApp());
}

class ReminderApp extends StatelessWidget {
  const ReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder App',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const ReminderHome(),
    );
  }
}

class ReminderHome extends StatefulWidget {
  const ReminderHome({super.key});

  @override
  State<ReminderHome> createState() => _ReminderHomeState();
}

class _ReminderHomeState extends State<ReminderHome> {
  final TextEditingController _titleController = TextEditingController();
  DateTime? _selectedTime;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String _formatSelected(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  Future<void> _scheduleFromInputs() async {
    final title = _titleController.text.trim();
    final date = _selectedTime;
    if (title.isEmpty || date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter title and pick a time')),
      );
      return;
    }

    if (date.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selected time is in the past')),
      );
      return;
    }

    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await NotificationService.scheduleNotification(
      id: id,
      title: title,
      body: 'Your reminder is due!',
      scheduledDate: date,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder scheduled ✅')),
    );
    _titleController.clear();
    setState(() => _selectedTime = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⏰ Reminder App')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Reminder title'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(_selectedTime == null
                      ? 'No time selected'
                      : 'Selected: ${_formatSelected(_selectedTime!)}'),
                ),
                ElevatedButton(
                  onPressed: () {
                    DatePicker.showDateTimePicker(context,
                        showTitleActions: true, onConfirm: (date) {
                          setState(() => _selectedTime = date);
                        }, currentTime: DateTime.now());
                  },
                  child: const Text('Pick Time'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _scheduleFromInputs(),
              icon: const Icon(Icons.alarm_add),
              label: const Text('Schedule Reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
