import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/customer.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final db = DatabaseHelper();
  List<Customer> customers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    customers = await db.getCustomers();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: customers.isEmpty
          ? const Center(child: Text('لا يوجد عملاء'))
          : ListView.builder(
              itemCount: customers.length,
              itemBuilder: (_, i) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(customers[i].name),
                subtitle: Text(customers[i].phone ?? ''),
                trailing: Text(
                    customers[i].openingBalance.toStringAsFixed(2),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: customers[i].openingBalance >= 0
                            ? Colors.green
                            : Colors.red)),
                onTap: () => _showCustomerDialog(customer: customers[i]),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showCustomerDialog(),
      ),
    );
  }

  Future<void> _showCustomerDialog({Customer? customer}) async {
    final nameCtrl = TextEditingController(text: customer?.name ?? '');
    final phoneCtrl = TextEditingController(text: customer?.phone ?? '');
    final emailCtrl = TextEditingController(text: customer?.email ?? '');
    final addressCtrl = TextEditingController(text: customer?.address ?? '');
    final notesCtrl = TextEditingController(text: customer?.notes ?? '');
    final balanceCtrl = TextEditingController(
        text: customer?.openingBalance.toString() ?? '0');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(customer == null ? 'إضافة عميل' : 'تعديل عميل'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم')),
              TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'الهاتف')),
              TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'البريد')),
              TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(labelText: 'العنوان')),
              TextField(
                  controller: balanceCtrl,
                  decoration:
                      const InputDecoration(labelText: 'الرصيد الافتتاحي'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظات')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () async {
                final c = Customer(
                  id: customer?.id,
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  email: emailCtrl.text,
                  address: addressCtrl.text,
                  openingBalance: double.tryParse(balanceCtrl.text) ?? 0,
                  notes: notesCtrl.text,
                );
                if (customer == null) {
                  await db.insertCustomer(c);
                } else {
                  await db.updateCustomer(c);
                }
                Navigator.pop(ctx);
                _load();
              },
              child: const Text('حفظ')),
        ],
      ),
    );
  }
}
