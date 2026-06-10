import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/database_helper.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> _expenses = [];
  DateTime _selectedMonth = DateTime.now();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _loading = true);
    final expenses = await DatabaseHelper.instance.getExpensesByMonth(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    setState(() {
      _expenses = expenses;
      _loading = false;
    });
  }

  double get _total => _expenses.fold(0, (sum, e) => sum + e.amount);

  String _getCategoryIcon(String category) {
    final cat = kCategories.firstWhere(
      (c) => c['name'] == category,
      orElse: () => kCategories.last,
    );
    return cat['icon'] as String;
  }

  int _getCategoryColor(String category) {
    final cat = kCategories.firstWhere(
      (c) => c['name'] == category,
      orElse: () => kCategories.last,
    );
    return cat['color'] as int;
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy', 'ru').format(_selectedMonth);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои расходы'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Month selector + total
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                Column(
                  children: [
                    Text(monthLabel,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      '${_total.toStringAsFixed(2)} ₼',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Expenses list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _expenses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 64,
                                color: colorScheme.outline),
                            const SizedBox(height: 12),
                            Text('Нет расходов за этот месяц',
                                style: TextStyle(color: colorScheme.outline)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadExpenses,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                          itemCount: _expenses.length,
                          itemBuilder: (ctx, i) {
                            final e = _expenses[i];
                            final color = Color(_getCategoryColor(e.category));
                            return Dismissible(
                              key: Key(e.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade400,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              onDismissed: (_) async {
                                await DatabaseHelper.instance
                                    .deleteExpense(e.id);
                                setState(() => _expenses.removeAt(i));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Расход удалён')),
                                );
                              },
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    child: Text(
                                        _getCategoryIcon(e.category),
                                        style: const TextStyle(fontSize: 20)),
                                  ),
                                  title: Text(e.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  subtitle: Text(
                                    '${e.category}  •  ${DateFormat('dd MMM', 'ru').format(e.date)}',
                                    style:
                                        TextStyle(color: colorScheme.outline),
                                  ),
                                  trailing: Text(
                                    '−${e.amount.toStringAsFixed(2)} ₼',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade400,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
