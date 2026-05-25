import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';

class GeneralLedgerScreen extends StatefulWidget {
  const GeneralLedgerScreen({super.key});

  @override
  State<GeneralLedgerScreen> createState() => _GeneralLedgerScreenState();
}

class _GeneralLedgerScreenState extends State<GeneralLedgerScreen> {
  final db = DatabaseHelper();
  List<Account> accounts = [];
  Account? selectedAccount;
  List<Map<String, dynamic>> transactions = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    accounts = await db.getAccounts();
    setState(() => loading = false);
  }

  Future<void> _loadTransactions() async {
    if (selectedAccount == null) return;
    setState(() => loading = true);
    final database = await db.database;
    final result = await database.rawQuery('''
      SELECT je.date, je.entry_number, je.description,
             jel.debit_amount, jel.credit_amount
      FROM journal_entry_lines jel
      JOIN journal_entries je ON jel.journal_entry_id = je.id
      WHERE jel.account_id = ?
      ORDER BY je.date ASC
    ''', [selectedAccount!.id]);
    transactions = result;
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دفتر الأستاذ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<Account>(
              value: selectedAccount,
              decoration: const InputDecoration(labelText: 'اختر الحساب'),
              items: accounts
                  .map((a) => DropdownMenuItem(
                      value: a, child: Text('${a.code} - ${a.name}')))
                  .toList(),
              onChanged: (v) {
                setState(() => selectedAccount = v);
                _loadTransactions();
              },
            ),
          ),
          if (loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (selectedAccount != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(selectedAccount!.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('الرصيد: ${selectedAccount!.balance.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: transactions.isEmpty
                  ? const Center(child: Text('لا توجد حركات'))
                  : ListView.builder(
                      itemCount: transactions.length + 1,
                      itemBuilder: (_, i) {
                        if (i == 0) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Expanded(flex: 2, child: Text('التاريخ')),
                                Expanded(flex: 2, child: Text('البيان')),
                                Expanded(child: Text('مدين')),
                                Expanded(child: Text('دائن')),
                              ],
                            ),
                          );
                        }
                        final t = transactions[i - 1];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                  flex: 2,
                                  child: Text(t['date'].toString().split(' ')[0])),
                              Expanded(
                                  flex: 2,
                                  child: Text(
                                      '${t['entry_number']} - ${t['description']}')),
                              Expanded(
                                  child: Text(
                                      (t['debit_amount'] as num).toStringAsFixed(2))),
                              Expanded(
                                  child: Text((t['credit_amount'] as num)
                                      .toStringAsFixed(2))),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
