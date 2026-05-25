class Payment {
  final int? id;
  final int invoiceId;
  final double amount;
  final DateTime date;
  final String? reference;
  final String? notes;

  Payment({
    this.id,
    required this.invoiceId,
    required this.amount,
    required this.date,
    this.reference,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoice_id': invoiceId,
        'amount': amount,
        'date': date.toIso8601String(),
        'reference': reference,
        'notes': notes,
      };

  factory Payment.fromMap(Map<String, dynamic> map) => Payment(
        id: map['id'],
        invoiceId: map['invoice_id'],
        amount: (map['amount'] ?? 0.0).toDouble(),
        date: DateTime.parse(map['date']),
        reference: map['reference'],
        notes: map['notes'],
      );
}
