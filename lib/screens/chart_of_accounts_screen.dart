import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account.dart';

class ChartOfAccountsScreen extends StatefulWidget {
  const ChartOfAccountsScreen({super.key});

  @override
  State<ChartOfAccountsScreen> createState() => _ChartOfAccountsScreenState();
}

class _ChartOfAccountsScreenState extends State<ChartOfAccountsScreen> {
  final db = DatabaseHelper();
  List<Account> accounts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() => loading = true);
    accounts = await db.getAccounts();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: accounts.isEmpty
          ? const Center(child: Text('لا توجد حسابات'))
          : ListView.builder(
              itemCount: accounts.length,
              itemBuilder: (_, i) => _buildAccountTile(accounts[i]),
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAccountDialog(),
      ),
    );
  }

  Widget _buildAccountTile(Account account) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getColor(account.type),
        child: Text(account.code, style: const TextStyle(fontSize: 10, color: Colors.white)),
      ),
      title: Text(account.name),
      subtitle: Text(account.type.arabicName),
      trailing: Text(account.balance.toStringAsFixed(2),
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: account.balance >= 0 ? Colors.green : Colors.red)),
      onTap: () => _showAccountDialog(account: account),
    );
  }

  Color _getColor(AccountType type) {
    switch (type) {
      case AccountType.asset:
        return Colors.blue;
      case AccountType.liability:
        return Colors.orange;
      case AccountType.equity:
        return Colors.purple;
      case AccountType.revenue:
        return Colors.green;
      case AccountType.expense:
        return Colors.red;
    }
  }

  Future<void> _showAccountDialog({Account? account}) async {
    final codeCtrl = TextEditingController(text: account?.code ?? '');
    final nameCtrl = TextEditingController(text: account?.name ?? '');
    AccountType selectedType = account?.type ?? AccountType.asset;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(account == null ? 'إضافة حساب' : 'تعديل حساب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'كود الحساب')),
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'اسم الحساب')),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountType>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'نوع الحساب'),
                items: AccountType.values
                    .map((t) => DropdownMenuItem(
                        value: t, child: Text(t.arabicName)))
                    .toList(),
                onChanged: (v) => selectedType = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () async {
                if (account == null) {
                  await db.insertAccount(Account(
                    code: codeCtrl.text,
                    name: nameCtrl.text,
                    type: selectedType,
                  ));
                } else {
                  await db.updateAccount(account.copyWith(
                    code: codeCtrl.text,
                    name: nameCtrl.text,
                    type: selectedType,
                  ));
                }
                Navigator.pop(ctx);
                _loadAccounts();
              },
              child: const Text('حفظ')),
        ],
      ),
    );
  }
}
