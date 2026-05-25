import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/account.dart';
import '../models/journal_entry.dart';

class JournalEntryScreen extends StatefulWidget {
  const JournalEntryScreen({super.key});

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  final db = DatabaseHelper();
  List<JournalEntry> entries = [];
  List<Account> accounts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => loading = true);
    entries = await db.getJournalEntries();
    accounts = await db.getAccounts();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: entries.isEmpty
            ? const Center(child: Text('لا توجد قيود يومية'))
            : ListView.builder(
                itemCount: entries.length,
                itemBuilder: (_, i) => _buildEntryCard(entries[i]),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showNewEntryDialog(),
      ),
    );
  }

  Widget _buildEntryCard(JournalEntry entry) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        leading: CircleAvatar(
          child: Text(entry.entryNumber.split('-').last),
        ),
        title: Text(entry.entryNumber),
        subtitle: Text('${entry.date.toString().split(' ')[0]} - ${entry.description}'),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              children: [
                const TableRow(
                  children: [
                    Text('الحساب', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('مدين', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('دائن', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                ...entry.lines.map((line) => TableRow(
                      children: [
                        Text(line.accountId.toString()),
                        Text(line.debitAmount.toStringAsFixed(2)),
                        Text(line.creditAmount.toStringAsFixed(2)),
                      ],
                    )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الإجمالي: ${entry.totalDebit.toStringAsFixed(2)}'),
                Text('الإجمالي: ${entry.totalCredit.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showNewEntryDialog() async {
    final descCtrl = TextEditingController();
    final dateCtrl =
        TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    final lines = <_EntryLineModel>[];
    lines.add(_EntryLineModel());

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('قيد يومية جديد'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(labelText: 'التاريخ')),
                  TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: 'البيان')),
                  const SizedBox(height: 16),
                  const Text('تفاصيل القيد',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...lines.asMap().entries.map((entry) {
                    final i = entry.key;
                    final line = entry.value;
                    return Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: line.accountId,
                            decoration: const InputDecoration(labelText: 'الحساب'),
                            items: accounts
                                .map((a) => DropdownMenuItem(
                                    value: a.id, child: Text('${a.code} - ${a.name}')))
                                .toList(),
                            onChanged: (v) => line.accountId = v!,
                          ),
                        ),
                        SizedBox(
                            width: 100,
                            child: TextField(
                              decoration: const InputDecoration(labelText: 'مدين'),
                              keyboardType: TextInputType.number,
                              onChanged: (v) =>
                                  line.debit = double.tryParse(v) ?? 0,
                            )),
                        SizedBox(
                            width: 100,
                            child: TextField(
                              decoration: const InputDecoration(labelText: 'دائن'),
                              keyboardType: TextInputType.number,
                              onChanged: (v) =>
                                  line.credit = double.tryParse(v) ?? 0,
                            )),
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: lines.length > 1
                              ? () {
                                  lines.removeAt(i);
                                  setDialogState(() {});
                                }
                              : null,
                        ),
                      ],
                    );
                  }),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة سطر'),
                    onPressed: () {
                      lines.add(_EntryLineModel());
                      setDialogState(() {});
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء')),
            FilledButton(
                onPressed: () async {
                  final totalDebit =
                      lines.fold(0.0, (sum, l) => sum + l.debit);
                  final totalCredit =
                      lines.fold(0.0, (sum, l) => sum + l.credit);
                  if ((totalDebit - totalCredit).abs() > 0.01) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('يجب أن يتساوى مجموع المدين والدائن')),
                    );
                    return;
                  }
                  final entryNumber = await db.getNextEntryNumber();
                  await db.insertJournalEntry(JournalEntry(
                    entryNumber: entryNumber,
                    date: DateTime.parse(dateCtrl.text),
                    description: descCtrl.text,
                    lines: lines
                        .where((l) => l.accountId != null)
                        .map((l) => JournalEntryLine(
                              journalEntryId: 0,
                              accountId: l.accountId!,
                              debitAmount: l.debit,
                              creditAmount: l.credit,
                            ))
                        .toList(),
                  ));
                  Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('ترحيل')),
          ],
        ),
      ),
    );
  }
}

class _EntryLineModel {
  int? accountId;
  double debit = 0;
  double credit = 0;
}
