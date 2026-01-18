import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/expense_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (expenses) {
          if (expenses.isEmpty) {
            return const Center(
              child: Text('Belum ada data untuk ditampilkan'),
            );
          }

          // Calculate category totals
          final Map<String, double> categoryTotals = {};
          final Map<String, String> categoryIcons = {};
          final Map<String, Color> categoryColors = {};

          for (var expense in expenses) {
            final categoryName = expense.category?.name ?? 'Unknown';
            categoryTotals[categoryName] = 
                (categoryTotals[categoryName] ?? 0) + expense.amount;
            categoryIcons[categoryName] = expense.category?.icon ?? '📦';
            categoryColors[categoryName] = Color(
              int.parse('FF${expense.category?.color ?? 'AA96DA'}', radix: 16),
            );
          }

          final total = categoryTotals.values.fold<double>(0, (a, b) => a + b);

          // Calculate daily expenses for last 7 days
          final now = DateTime.now();
          final dailyExpenses = <DateTime, double>{};
          
          for (int i = 6; i >= 0; i--) {
            final date = DateTime(now.year, now.month, now.day - i);
            dailyExpenses[date] = 0;
          }

          for (var expense in expenses) {
            final date = DateTime(
              expense.date.year,
              expense.date.month,
              expense.date.day,
            );
            if (dailyExpenses.containsKey(date)) {
              dailyExpenses[date] = (dailyExpenses[date] ?? 0) + expense.amount;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Total Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Total Pengeluaran',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        NumberFormat.currency(
                          locale: 'id_ID',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(total),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Pie Chart
              const Text(
                'Pengeluaran per Kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: PieChart(
                  PieChartData(
                    sections: categoryTotals.entries.map((entry) {
                      final percentage = (entry.value / total) * 100;
                      return PieChartSectionData(
                        value: entry.value,
                        title: '${percentage.toStringAsFixed(1)}%',
                        color: categoryColors[entry.key],
                        radius: 100,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Category List
              const Text(
                'Detail per Kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...categoryTotals.entries.map((entry) {
                final percentage = (entry.value / total) * 100;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: categoryColors[entry.key],
                      child: Text(
                        categoryIcons[entry.key] ?? '📦',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(entry.key),
                    subtitle: Text('${percentage.toStringAsFixed(1)}%'),
                    trailing: Text(
                      NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(entry.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),

              // Bar Chart - Last 7 Days
              const Text(
                'Pengeluaran 7 Hari Terakhir',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: dailyExpenses.values.isEmpty 
                        ? 100000 
                        : dailyExpenses.values.reduce((a, b) => a > b ? a : b) * 1.2,
                    barGroups: dailyExpenses.entries.toList().asMap().entries.map((entry) {
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value.value,
                            color: Colors.deepPurple,
                            width: 20,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && 
                                value.toInt() < dailyExpenses.length) {
                              final date = dailyExpenses.keys.elementAt(value.toInt());
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  DateFormat('EEE').format(date),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    gridData: FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}