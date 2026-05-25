import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/invoice.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final db = DatabaseHelper();
  List<Invoice> invoices = [];
  bool loading = true;
  InvoiceType filter = InvoiceType.sales;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    invoices = await db.getInvoices(type: filter);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: Column(
        children: [
          SegmentedButton<InvoiceType>(
            segments: const [
              ButtonSegment(
                  value: InvoiceType.sales, label: Text('فواتير بيع')),
              ButtonSegment(
                  value: InvoiceType.purchase, label: Text('فواتير شراء')),
            ],
            selected: {filter},
            onSelectionChanged: (s) {
              setState(() => filter = s.first);
              _load();
            },
          ),
          Expanded(
            child: invoices.isEmpty
                ? const Center(child: Text('لا توجد فواتير'))
                : ListView.builder(
                    itemCount: invoices.length,
                    itemBuilder: (_, i) =>
                        _buildInvoiceCard(invoices[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showInvoiceDialog(),
      ),
    );
  }

  Widget _buildInvoiceCard(Invoice invoice) {
    final statusText = invoice.status == InvoiceStatus.draft
        ? 'مسودة'
        : invoice.status == InvoiceStatus.confirmed
            ? 'مؤكدة'
            : invoice.status == InvoiceStatus.paid
                ? 'مدفوعة'
                : 'ملغية';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: invoice.type == InvoiceType.sales
              ? Colors.green
              : Colors.orange,
          child: Text(invoice.invoiceNumber.split('-').last,
              style: const TextStyle(color: Colors.white)),
        ),
        title: Text(invoice.invoiceNumber),
        subtitle: Text(
            '${invoice.date.toString().split(' ')[0]} - $statusText'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(invoice.totalAmount.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (invoice.remainingAmount > 0)
              Text('متبقي: ${invoice.remainingAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 12, color: Colors.red)),
          ],
        ),
        onTap: () => _showInvoiceDialog(invoice: invoice),
      ),
    );
  }

  Future<void> _showInvoiceDialog({Invoice? invoice}) async {
    final dateCtrl = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(invoice?.date ?? DateTime.now()));
    final notesCtrl = TextEditingController(text: invoice?.notes ?? '');
    final lines = <_InvoiceLineModel>[];
    if (invoice != null) {
      for (final l in invoice.lines) {
        lines.add(_InvoiceLineModel(
          description: l.description,
          quantity: l.quantity,
          unitPrice: l.unitPrice,
        ));
      }
    } else {
      lines.add(_InvoiceLineModel());
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(invoice == null
              ? 'فاتورة ${filter == InvoiceType.sales ? 'بيع' : 'شراء'} جديدة'
              : 'فاتورة ${invoice.invoiceNumber}'),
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
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'ملاحظات')),
                  const SizedBox(height: 16),
                  const Text('البنود',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...lines.asMap().entries.map((entry) {
                    final i = entry.key;
                    final line = entry.value;
                    return Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: TextEditingController(text: line.description),
                            decoration: const InputDecoration(labelText: 'البيان'),
                            onChanged: (v) => line.description = v,
                          ),
                        ),
                        SizedBox(
                            width: 80,
                            child: TextField(
                              controller:
                                  TextEditingController(text: line.quantity.toString()),
                              decoration: const InputDecoration(labelText: 'الكمية'),
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                line.quantity = double.tryParse(v) ?? 1;
                                setDialogState(() {});
                              },
                            )),
                        SizedBox(
                            width: 100,
                            child: TextField(
                              controller:
                                  TextEditingController(text: line.unitPrice.toString()),
                              decoration:
                                  const InputDecoration(labelText: 'السعر'),
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                line.unitPrice = double.tryParse(v) ?? 0;
                                setDialogState(() {});
                              },
                            )),
                        SizedBox(
                            width: 80,
                            child: Text(
                                (line.quantity * line.unitPrice)
                                    .toStringAsFixed(2))),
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
                    label: const Text('إضافة بند'),
                    onPressed: () {
                      lines.add(_InvoiceLineModel());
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
                  if (invoice != null) {
                    Navigator.pop(ctx);
                    return;
                  }
                  final total = lines.fold<double>(
                      0.0, (sum, l) => sum + (l.quantity * l.unitPrice));
                  final invNumber =
                      await db.getNextInvoiceNumber(filter);
                  await db.insertInvoice(Invoice(
                    invoiceNumber: invNumber,
                    date: DateTime.parse(dateCtrl.text),
                    type: filter,
                    partyId: 1,
                    partyType: filter == InvoiceType.sales
                        ? 'customer'
                        : 'supplier',
                    totalAmount: total,
                    status: InvoiceStatus.confirmed,
                    notes: notesCtrl.text,
                    lines: lines
                        .map((l) => InvoiceLine(
                              invoiceId: 0,
                              description: l.description,
                              quantity: l.quantity,
                              unitPrice: l.unitPrice,
                              total: l.quantity * l.unitPrice,
                            ))
                        .toList(),
                  ));
                  Navigator.pop(ctx);
                  _load();
                },
                child: const Text('حفظ')),
          ],
        ),
      ),
    );
  }
}

class _InvoiceLineModel {
  String description;
  double quantity;
  double unitPrice;

  _InvoiceLineModel({
    this.description = '',
    this.quantity = 1,
    this.unitPrice = 0,
  });
}
