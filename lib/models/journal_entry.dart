class JournalEntry {
  final int? id;
  final String entryNumber;
  final DateTime date;
  final String description;
  final DateTime createdAt;
  final List<JournalEntryLine> lines;

  JournalEntry({
    this.id,
    required this.entryNumber,
    required this.date,
    required this.description,
    DateTime? createdAt,
    this.lines = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  double get totalDebit =>
      lines.fold(0.0, (sum, line) => sum + line.debitAmount);
  double get totalCredit =>
      lines.fold(0.0, (sum, line) => sum + line.creditAmount);

  Map<String, dynamic> toMap() => {
        'id': id,
        'entry_number': entryNumber,
        'date': date.toIso8601String(),
        'description': description,
        'created_at': createdAt.toIso8601String(),
      };

  factory JournalEntry.fromMap(Map<String, dynamic> map) => JournalEntry(
        id: map['id'],
        entryNumber: map['entry_number'],
        date: DateTime.parse(map['date']),
        description: map['description'],
        createdAt: DateTime.parse(map['created_at']),
      );
}

class JournalEntryLine {
  final int? id;
  final int journalEntryId;
  final int accountId;
  final double debitAmount;
  final double creditAmount;

  JournalEntryLine({
    this.id,
    required this.journalEntryId,
    required this.accountId,
    this.debitAmount = 0.0,
    this.creditAmount = 0.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'journal_entry_id': journalEntryId,
        'account_id': accountId,
        'debit_amount': debitAmount,
        'credit_amount': creditAmount,
      };

  factory JournalEntryLine.fromMap(Map<String, dynamic> map) =>
      JournalEntryLine(
        id: map['id'],
        journalEntryId: map['journal_entry_id'],
        accountId: map['account_id'],
        debitAmount: (map['debit_amount'] ?? 0.0).toDouble(),
        creditAmount: (map['credit_amount'] ?? 0.0).toDouble(),
      );
}
