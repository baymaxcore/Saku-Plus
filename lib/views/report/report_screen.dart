import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final userId = authViewModel.currentUser?.uid;
      final reportViewModel = Provider.of<ReportViewModel>(context, listen: false);
      if (userId != null) {
        reportViewModel.init(userId);
      } else {
        reportViewModel.initDummy();
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportViewModel = Provider.of<ReportViewModel>(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Laporan'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: reportViewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.only(bottom: 80),
                  children: [
                  const Text('Pemasukan vs Pengeluaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      children: [
                        _reportSummaryRow('Pemasukan', reportViewModel.totalIncome, const Color(0xFF4CAF50)),
                        const SizedBox(height: 12),
                        _reportSummaryRow('Pengeluaran', reportViewModel.totalExpense, const Color(0xFFFF5252)),
                        const SizedBox(height: 12),
                        _reportSummaryRow('Sisa', reportViewModel.balance, const Color(0xFF4CAF50)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Pengeluaran per Kategori', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  AspectRatio(
                    aspectRatio: 1.4,
                    child: reportViewModel.expenseByCategory.isEmpty
                        ? const Center(child: Text('Belum ada pengeluaran.'))
                        : PieChart(
                            PieChartData(
                              sections: reportViewModel.expenseByCategory.entries.map((entry) {
                                final index = reportViewModel.expenseByCategory.keys.toList().indexOf(entry.key);
                                final colors = [const Color(0xFF4CAF50), const Color(0xFFFF5252), const Color(0xFF2196F3), const Color(0xFF9C27B0)];
                                return PieChartSectionData(
                                  value: entry.value,
                                  title: '${(entry.value / (reportViewModel.totalExpense <= 0 ? 1 : reportViewModel.totalExpense) * 100).round()}%',
                                  color: colors[index % colors.length],
                                  radius: 80,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                );
                              }).toList(),
                              sectionsSpace: 4,
                              centerSpaceRadius: 32,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  ...reportViewModel.expenseByCategory.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(entry.value)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  const Text('Grafik Pengeluaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  AspectRatio(
                    aspectRatio: 1.7,
                    child: reportViewModel.expenseByCategory.isEmpty
                        ? const Center(child: Text('Belum ada data grafik.'))
                        : BarChart(
                            BarChartData(
                              barGroups: reportViewModel.expenseByCategory.entries.map((entry) {
                                final index = reportViewModel.expenseByCategory.keys.toList().indexOf(entry.key);
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: entry.value,
                                      color: const Color(0xFFFF5252),
                                      width: 18,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ],
                                );
                              }).toList(),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (double value, TitleMeta meta) {
                                      final index = value.toInt();
                                      if (index < 0 || index >= reportViewModel.expenseByCategory.keys.length) return const SizedBox();
                                      final label = reportViewModel.expenseByCategory.keys.elementAt(index);
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(label, style: const TextStyle(fontSize: 10)),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: FlGridData(show: false),
                            ),
                          ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
    );
  }

  Widget _reportSummaryRow(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        Text(NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
