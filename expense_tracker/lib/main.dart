import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('expenses');
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const ExpenseHomeScreen(),
    );
  }
}

class ExpenseHomeScreen extends StatefulWidget {
  const ExpenseHomeScreen({super.key});

  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  final Box _box = Hive.box('expenses');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  void _addExpense() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty || amount == null) return;

    _box.add({
      'title': title,
      'amount': amount,
      'date': DateTime.now().toString(),
    });

    _titleController.clear();
    _amountController.clear();
    setState(() {});
  }

  void _deleteExpense(int index) {
    _box.deleteAt(index);
    setState(() {});
  }

  /// 🔹 Nhóm chi tiêu theo ngày (để hiển thị trên biểu đồ)
  Map<String, double> get _dailyTotals {
    final Map<String, double> dailyData = {};
    for (var expense in _box.values) {
      final date = DateTime.parse(expense['date']).toString().substring(0, 10);
      dailyData[date] = (dailyData[date] ?? 0) + (expense['amount'] as double);
    }
    return dailyData;
  }

  @override
  Widget build(BuildContext context) {
    final dailyData = _dailyTotals;
    final sortedDates = dailyData.keys.toList()..sort();
    final barGroups = sortedDates.asMap().entries.map((entry) {
      int index = entry.key;
      String date = entry.value;
      double amount = dailyData[date]!;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: amount,
            color: Colors.teal,
            width: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('💰 Expense Tracker')),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No expenses added yet.'));
          }

          final expenses = box.values.toList();

          return Column(
            children: [
              // 🔹 Biểu đồ chi tiêu theo ngày
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() < sortedDates.length) {
                                    return Text(
                                      sortedDates[value.toInt()].substring(8, 10),
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          barGroups: barGroups,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 🔹 Danh sách chi tiêu
              Expanded(
                flex: 3,
                child: ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    final expense = box.getAt(index);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(expense['title']),
                        subtitle: Text(expense['date'].toString().substring(0, 16)),
                        trailing: Text(
                          '\$${expense['amount'].toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onLongPress: () => _deleteExpense(index),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _addExpense();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
