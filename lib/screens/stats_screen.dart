import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/database_helper.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<Expense> _expenses = [];
  DateTime _selectedMonth = DateTime.now();
  bool _loading = true;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _load();
  }

  Map<String, double> get _byCategory {
    final map = <String, double>{};
    for (final e in _expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return Map.fromEntries(
        map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
  }

  // Daily totals for bar chart
  Map<int, double> get _byDay {
    final map = <int, double>{};
    for (final e in _expenses) {
      map[e.date.day] = (map[e.date.day] ?? 0) + e.amount;
    }
    return map;
  }

  double get _total => _expenses.fold(0, (s, e) => s + e.amount);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final monthLabel = DateFormat('MMMM yyyy', 'ru').format(_selectedMonth);

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month nav
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () => _changeMonth(-1)),
                      Column(
                        children: [
                          Text(monthLabel,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            '${_total.toStringAsFixed(2)} ₼',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () => _changeMonth(1)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_expenses.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 60),
                        child: Column(
                          children: [
                            Icon(Icons.bar_chart_outlined,
                                size: 64, color: colorScheme.outline),
                            const SizedBox(height: 12),
                            Text('Нет данных за этот месяц',
                                style:
                                    TextStyle(color: colorScheme.outline)),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Pie chart card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('По категориям',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 200,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: PieChart(
                                      PieChartData(
                                        pieTouchData: PieTouchData(
                                          touchCallback:
                                              (event, response) {
                                            setState(() {
                                              if (!event
                                                      .isInterestedForInteractions ||
                                                  response == null ||
                                                  response.touchedSection ==
                                                      null) {
                                                _touchedIndex = -1;
                                                return;
                                              }
                                              _touchedIndex = response
                                                  .touchedSection!
                                                  .touchedSectionIndex;
                                            });
                                          },
                                        ),
                                        sections: _buildPieSections(),
                                        sectionsSpace: 2,
                                        centerSpaceRadius: 40,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: _byCategory.entries
                                        .take(5)
                                        .map((entry) {
                                      final cat = kCategories.firstWhere(
                                          (c) => c['name'] == entry.key,
                                          orElse: () => kCategories.last);
                                      final color =
                                          Color(cat['color'] as int);
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 8),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: color,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${cat['icon']} ${entry.key}',
                                              style: const TextStyle(
                                                  fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category breakdown
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Детали',
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 12),
                            ..._byCategory.entries.map((entry) {
                              final cat = kCategories.firstWhere(
                                  (c) => c['name'] == entry.key,
                                  orElse: () => kCategories.last);
                              final color = Color(cat['color'] as int);
                              final percent =
                                  _total > 0 ? entry.value / _total : 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Text(cat['icon'] as String,
                                            style: const TextStyle(
                                                fontSize: 18)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: Text(entry.key,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w500))),
                                        Text(
                                          '${entry.value.toStringAsFixed(2)} ₼',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: color),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: percent,
                                      backgroundColor:
                                          color.withOpacity(0.15),
                                      valueColor:
                                          AlwaysStoppedAnimation(color),
                                      borderRadius:
                                          BorderRadius.circular(4),
                                    ),
                                    const SizedBox(height: 2),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        '${(percent * 100).toStringAsFixed(1)}%',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: colorScheme.outline),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Daily bar chart
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('По дням',
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 160,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: (_byDay.values.isEmpty
                                          ? 10
                                          : _byDay.values.reduce(
                                                  (a, b) => a > b ? a : b) *
                                              1.2),
                                  barGroups: _buildBarGroups(),
                                  borderData: FlBorderData(show: false),
                                  gridData: FlGridData(
                                    show: true,
                                    drawVerticalLine: false,
                                    horizontalInterval: null,
                                  ),
                                  titlesData: FlTitlesData(
                                    leftTitles: AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    rightTitles: AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    topTitles: AxisTitles(
                                        sideTitles:
                                            SideTitles(showTitles: false)),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (val, meta) {
                                          return Text(
                                            val.toInt().toString(),
                                            style: const TextStyle(
                                                fontSize: 10),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    final entries = _byCategory.entries.toList();
    return List.generate(entries.length, (i) {
      final entry = entries[i];
      final cat = kCategories.firstWhere((c) => c['name'] == entry.key,
          orElse: () => kCategories.last);
      final color = Color(cat['color'] as int);
      final isTouched = i == _touchedIndex;
      final percent = _total > 0 ? entry.value / _total * 100 : 0.0;
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: isTouched ? '${percent.toStringAsFixed(1)}%' : '',
        radius: isTouched ? 65 : 55,
        titleStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      );
    });
  }

  List<BarChartGroupData> _buildBarGroups() {
    final colorScheme = Theme.of(context).colorScheme;
    return _byDay.entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value,
            color: colorScheme.primary,
            width: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }
}
