import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/format_utils.dart';

class BalanceSheetScreen extends StatefulWidget {
  const BalanceSheetScreen({super.key});

  @override
  State<BalanceSheetScreen> createState() => _BalanceSheetScreenState();
}

class _BalanceSheetScreenState extends State<BalanceSheetScreen> {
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
    data = await db.getBalanceSheet();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الميزانية العمومية')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data == null
              ? const Center(child: Text('لا توجد بيانات'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('الميزانية العمومية',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    const Text('الأصول',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    ...((data!['assets'] as List).map((a) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(a['name']),
                              Text(FormatUtils.currency(a['amount'])),
                            ],
                          ),
                        ))),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي الأصول',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatUtils.currency(data!['total_assets']),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('الخصوم',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    ...((data!['liabilities'] as List).map((l) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l['name']),
                              Text(FormatUtils.currency(l['amount'])),
                            ],
                          ),
                        ))),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي الخصوم',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatUtils.currency(data!['total_liabilities']),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('حقوق الملكية',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    ...((data!['equities'] as List).map((e) => Padding(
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
                        const Text('إجمالي حقوق الملكية',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(FormatUtils.currency(data!['total_equity']),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(thickness: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('إجمالي الخصوم وحقوق الملكية',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          FormatUtils.currency(
                              data!['total_liabilities_equity']),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if ((data!['total_assets'] as num) ==
                        (data!['total_liabilities_equity'] as num))
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text('الميزانية متوازنة',
                              style: TextStyle(color: Colors.green)),
                        ],
                      )
                    else
                      Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                              'فرق: ${FormatUtils.currency((data!['total_assets'] as num) - (data!['total_liabilities_equity'] as num))}',
                              style: const TextStyle(color: Colors.red)),
                        ],
                      ),
                  ],
                ),
    );
  }
}
