import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/format_utils.dart';

class IncomeStatementScreen extends StatefulWidget {
  const IncomeStatementScreen({super.key});

  @override
  State<IncomeStatementScreen> createState() => _IncomeStatementScreenState();
}

class _IncomeStatementScreenState extends State<IncomeStatementScreen> {
  final db = DatabaseHelper();
  Map<String, dynamic>? data;
  bool loading = true;
  int year = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    data = await db.getIncomeStatement(year: year);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قائمة الدخل')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data == null
              ? const Center(child: Text('لا توجد بيانات'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('قائمة الدخل',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                    Text('عن السنة المالية $year',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    const Text('الإيرادات',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    ...((data!['revenues'] as List).map((r) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r['name']),
                              Text(FormatUtils.currency(r['amount'])),
                            ],
                          ),
                        ))),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي الإيرادات',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatUtils.currency(data!['total_revenue']),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('المصروفات',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    ...((data!['expenses'] as List).map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e['name']),
                              Text(FormatUtils.currency(e['amount'])),
                            ],
                          ),
                        ))),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي المصروفات',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatUtils.currency(data!['total_expense']),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(thickness: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('صافي الربح / الخسارة',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                          FormatUtils.currency(data!['net_income']),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: (data!['net_income'] as num) >= 0
                                  ? Colors.green
                                  : Colors.red),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
