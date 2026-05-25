import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/supplier.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final db = DatabaseHelper();
  List<Supplier> suppliers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    suppliers = await db.getSuppliers();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: suppliers.isEmpty
          ? const Center(child: Text('لا يوجد موردين'))
          : ListView.builder(
              itemCount: suppliers.length,
              itemBuilder: (_, i) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.business)),
                title: Text(suppliers[i].name),
                subtitle: Text(suppliers[i].phone ?? ''),
                trailing: Text(
                    suppliers[i].openingBalance.toStringAsFixed(2),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: suppliers[i].openingBalance >= 0
                            ? Colors.red
                            : Colors.green)),
                onTap: () => _showSupplierDialog(supplier: suppliers[i]),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showSupplierDialog(),
      ),
    );
  }

  Future<void> _showSupplierDialog({Supplier? supplier}) async {
    final nameCtrl = TextEditingController(text: supplier?.name ?? '');
    final phoneCtrl = TextEditingController(text: supplier?.phone ?? '');
    final emailCtrl = TextEditingController(text: supplier?.email ?? '');
    final addressCtrl = TextEditingController(text: supplier?.address ?? '');
    final notesCtrl = TextEditingController(text: supplier?.notes ?? '');
    final balanceCtrl = TextEditingController(
        text: supplier?.openingBalance.toString() ?? '0');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(supplier == null ? 'إضافة مورد' : 'تعديل مورد'),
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
                final s = Supplier(
                  id: supplier?.id,
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  email: emailCtrl.text,
                  address: addressCtrl.text,
                  openingBalance: double.tryParse(balanceCtrl.text) ?? 0,
                  notes: notesCtrl.text,
                );
                if (supplier == null) {
                  await db.insertSupplier(s);
                } else {
                  await db.updateSupplier(s);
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
