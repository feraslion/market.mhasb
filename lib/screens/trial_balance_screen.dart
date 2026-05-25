import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/format_utils.dart';

class TrialBalanceScreen extends StatefulWidget {
  const TrialBalanceScreen({super.key});

  @override
  State<TrialBalanceScreen> createState() => _TrialBalanceScreenState();
}

class _TrialBalanceScreenState extends State<TrialBalanceScreen> {
  final db = DatabaseHelper();
  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    data = await db.getTrialBalance();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ميزان المراجعة')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data == null
              ? const Center(child: Text('لا توجد بيانات'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('ميزان المراجعة',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    Table(
                      border: TableBorder.all(),
                      columnWidths: const {
                        0: FlexColumnWidth(1),
                        1: FlexColumnWidth(2),
                        2: FlexColumnWidth(1),
                        3: FlexColumnWidth(1),
                      },
                      children: [
                        const TableRow(
                          decoration: BoxDecoration(color: Colors.grey),
                          children: [
                            Text('الكود', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('الحساب', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('مدين', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('دائن', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        ...((data!['entries'] as List).map((entry) => TableRow(
                              children: [
                                Text(entry['code']),
                                Text(entry['account_name']),
                                Text((entry['debit'] as num).toStringAsFixed(2)),
                                Text((entry['credit'] as num).toStringAsFixed(2)),
                              ],
                            ))),
                        TableRow(
                          decoration: const BoxDecoration(color: Colors.grey),
                          children: [
                            const Text('الإجمالي',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const Text(''),
                            Text(
                                (data!['total_debit'] as num).toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                                (data!['total_credit'] as num).toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
