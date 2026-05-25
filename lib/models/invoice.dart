enum InvoiceType { sales, purchase }
enum InvoiceStatus { draft, confirmed, paid, cancelled }

class Invoice {
  final int? id;
  final String invoiceNumber;
  final DateTime date;
  final InvoiceType type;
  final int partyId;
  final String partyType;
  final double totalAmount;
  final double paidAmount;
  final InvoiceStatus status;
  final String? notes;
  final DateTime createdAt;
  final List<InvoiceLine> lines;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.date,
    required this.type,
    required this.partyId,
    required this.partyType,
    this.totalAmount = 0.0,
    this.paidAmount = 0.0,
    this.status = InvoiceStatus.draft,
    this.notes,
    DateTime? createdAt,
    this.lines = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  double get remainingAmount => totalAmount - paidAmount;

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoice_number': invoiceNumber,
        'date': date.toIso8601String(),
        'type': type.index,
        'party_id': partyId,
        'party_type': partyType,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'status': status.index,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory Invoice.fromMap(Map<String, dynamic> map) => Invoice(
        id: map['id'],
        invoiceNumber: map['invoice_number'],
        date: DateTime.parse(map['date']),
        type: InvoiceType.values[map['type']],
        partyId: map['party_id'],
        partyType: map['party_type'],
        totalAmount: (map['total_amount'] ?? 0.0).toDouble(),
        paidAmount: (map['paid_amount'] ?? 0.0).toDouble(),
        status: InvoiceStatus.values[map['status']],
        notes: map['notes'],
        createdAt: DateTime.parse(map['created_at']),
      );
}

class InvoiceLine {
  final int? id;
  final int invoiceId;
  final String description;
  final int? accountId;
  final double quantity;
  final double unitPrice;
  final double total;

  InvoiceLine({
    this.id,
    required this.invoiceId,
    required this.description,
    this.accountId,
    this.quantity = 1.0,
    this.unitPrice = 0.0,
    this.total = 0.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoice_id': invoiceId,
        'description': description,
        'account_id': accountId,
        'quantity': quantity,
        'unit_price': unitPrice,
        'total': total,
      };

  factory InvoiceLine.fromMap(Map<String, dynamic> map) => InvoiceLine(
        id: map['id'],
        invoiceId: map['invoice_id'],
        description: map['description'],
        accountId: map['account_id'],
        quantity: (map['quantity'] ?? 1.0).toDouble(),
        unitPrice: (map['unit_price'] ?? 0.0).toDouble(),
        total: (map['total'] ?? 0.0).toDouble(),
      );
}
