import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/account.dart';
import '../models/journal_entry.dart';
import '../models/customer.dart';
import '../models/supplier.dart';
import '../models/invoice.dart';
import '../models/transaction.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'accounting.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        type INTEGER NOT NULL,
        parent_id INTEGER,
        balance REAL DEFAULT 0,
        is_active INTEGER DEFAULT 1,
        FOREIGN KEY (parent_id) REFERENCES accounts(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE journal_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entry_number TEXT NOT NULL UNIQUE,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE journal_entry_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        journal_entry_id INTEGER NOT NULL,
        account_id INTEGER NOT NULL,
        debit_amount REAL DEFAULT 0,
        credit_amount REAL DEFAULT 0,
        FOREIGN KEY (journal_entry_id) REFERENCES journal_entries(id),
        FOREIGN KEY (account_id) REFERENCES accounts(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT,
        opening_balance REAL DEFAULT 0,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT,
        opening_balance REAL DEFAULT 0,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT NOT NULL UNIQUE,
        date TEXT NOT NULL,
        type INTEGER NOT NULL,
        party_id INTEGER NOT NULL,
        party_type TEXT NOT NULL,
        total_amount REAL DEFAULT 0,
        paid_amount REAL DEFAULT 0,
        status INTEGER DEFAULT 0,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invoice_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        account_id INTEGER,
        quantity REAL DEFAULT 1,
        unit_price REAL DEFAULT 0,
        total REAL DEFAULT 0,
        FOREIGN KEY (invoice_id) REFERENCES invoices(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        reference TEXT,
        notes TEXT,
        FOREIGN KEY (invoice_id) REFERENCES invoices(id)
      )
    ''');

    await _seedDefaultAccounts(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<void> _seedDefaultAccounts(Database db) async {
    final accounts = [
      {'code': '1', 'name': 'الأصول', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.1', 'name': 'الأصول المتداولة', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.1.1', 'name': 'النقدية', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.1.2', 'name': 'البنوك', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.1.3', 'name': 'حسابات العملاء', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.2', 'name': 'الأصول الثابتة', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '1.2.1', 'name': 'الأجهزة والمعدات', 'type': AccountType.asset.index, 'parent_id': null},
      {'code': '2', 'name': 'الخصوم', 'type': AccountType.liability.index, 'parent_id': null},
      {'code': '2.1', 'name': 'الخصوم المتداولة', 'type': AccountType.liability.index, 'parent_id': null},
      {'code': '2.1.1', 'name': 'حسابات الموردين', 'type': AccountType.liability.index, 'parent_id': null},
      {'code': '2.1.2', 'name': 'الضرائب المستحقة', 'type': AccountType.liability.index, 'parent_id': null},
      {'code': '3', 'name': 'حقوق الملكية', 'type': AccountType.equity.index, 'parent_id': null},
      {'code': '3.1', 'name': 'رأس المال', 'type': AccountType.equity.index, 'parent_id': null},
      {'code': '3.2', 'name': 'الأرباح المحتجزة', 'type': AccountType.equity.index, 'parent_id': null},
      {'code': '4', 'name': 'الإيرادات', 'type': AccountType.revenue.index, 'parent_id': null},
      {'code': '4.1', 'name': 'إيرادات المبيعات', 'type': AccountType.revenue.index, 'parent_id': null},
      {'code': '4.2', 'name': 'إيرادات أخرى', 'type': AccountType.revenue.index, 'parent_id': null},
      {'code': '5', 'name': 'المصروفات', 'type': AccountType.expense.index, 'parent_id': null},
      {'code': '5.1', 'name': 'مصروفات تشغيلية', 'type': AccountType.expense.index, 'parent_id': null},
      {'code': '5.2', 'name': 'مصروفات إدارية', 'type': AccountType.expense.index, 'parent_id': null},
      {'code': '5.3', 'name': 'مصروفات رواتب', 'type': AccountType.expense.index, 'parent_id': null},
    ];

    for (final acc in accounts) {
      await db.insert('accounts', acc);
    }
  }

  Future<String> getNextEntryNumber() async {
    final db = await database;
    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM journal_entries WHERE strftime('%Y-%m', date) = strftime('%Y-%m', 'now')");
    final count = (result.first['count'] as int) + 1;
    final now = DateTime.now();
    return 'Q-${now.year}-${now.month.toString().padLeft(2, '0')}-$count';
  }

  Future<String> getNextInvoiceNumber(InvoiceType type) async {
    final db = await database;
    final prefix = type == InvoiceType.sales ? 'SALE' : 'PUR';
    final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM invoices WHERE type = ? AND strftime('%Y-%m', date) = strftime('%Y-%m', 'now')",
        [type.index]);
    final count = (result.first['count'] as int) + 1;
    final now = DateTime.now();
    return '$prefix-${now.year}-${now.month.toString().padLeft(2, '0')}-$count';
  }

  Future<int> insertAccount(Account account) async {
    final db = await database;
    return await db.insert('accounts', account.toMap()..remove('id'));
  }

  Future<int> updateAccount(Account account) async {
    final db = await database;
    return await db.update('accounts', account.toMap(),
        where: 'id = ?', whereArgs: [account.id]);
  }

  Future<int> deleteAccount(int id) async {
    final db = await database;
    return await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Account>> getAccounts({AccountType? type}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    if (type != null) {
      where = 'type = ?';
      whereArgs = [type.index];
    }
    final maps = await db.query('accounts',
        where: where, whereArgs: whereArgs, orderBy: 'code ASC');
    return maps.map((m) => Account.fromMap(m)).toList();
  }

  Future<Account?> getAccount(int id) async {
    final db = await database;
    final maps = await db.query('accounts', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Account.fromMap(maps.first);
  }

  Future<int> insertJournalEntry(JournalEntry entry) async {
    final db = await database;
    final id = await db.transaction((txn) async {
      final entryId =
          await txn.insert('journal_entries', entry.toMap()..remove('id'));
      for (final line in entry.lines) {
        await txn.insert('journal_entry_lines', {
          'journal_entry_id': entryId,
          'account_id': line.accountId,
          'debit_amount': line.debitAmount,
          'credit_amount': line.creditAmount,
        });
        final account = await txn.query('accounts',
            where: 'id = ?', whereArgs: [line.accountId]);
        if (account.isNotEmpty) {
          final acc = Account.fromMap(account.first);
          final newBalance = acc.balance + line.debitAmount - line.creditAmount;
          await txn.update('accounts',
              {'balance': newBalance}, where: 'id = ?', whereArgs: [line.accountId]);
        }
      }
      return entryId;
    });
    return id;
  }

  Future<List<JournalEntry>> getJournalEntries(
      {DateTime? from, DateTime? to}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    if (from != null && to != null) {
      where = 'date BETWEEN ? AND ?';
      whereArgs = [from.toIso8601String(), to.toIso8601String()];
    }
    final maps = await db.query('journal_entries',
        where: where, whereArgs: whereArgs, orderBy: 'date DESC');
    final entries = <JournalEntry>[];
    for (final map in maps) {
      final entryLines = await getJournalEntryLines(map['id'] as int);
      final entry = JournalEntry.fromMap(map);
      entries.add(JournalEntry(
        id: entry.id,
        entryNumber: entry.entryNumber,
        date: entry.date,
        description: entry.description,
        createdAt: entry.createdAt,
        lines: entryLines,
      ));
    }
    return entries;
  }

  Future<List<JournalEntryLine>> getJournalEntryLines(int entryId) async {
    final db = await database;
    final maps = await db.query('journal_entry_lines',
        where: 'journal_entry_id = ?', whereArgs: [entryId]);
    return maps.map((m) => JournalEntryLine.fromMap(m)).toList();
  }

  Future<Map<String, dynamic>> getTrialBalance(
      {DateTime? from, DateTime? to}) async {
    final db = await database;
    final accounts = await getAccounts();
    final trialBalance = <Map<String, dynamic>>[];

    double totalDebit = 0;
    double totalCredit = 0;

    for (final account in accounts) {
      String? dateFilter;
      List<dynamic> whereArgs = [account.id];
      if (from != null && to != null) {
        dateFilter =
            'AND je.date BETWEEN ? AND ?';
        whereArgs = [account.id, from.toIso8601String(), to.toIso8601String()];
      }

      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(jel.debit_amount), 0) as debit,
               COALESCE(SUM(jel.credit_amount), 0) as credit
        FROM journal_entry_lines jel
        JOIN journal_entries je ON jel.journal_entry_id = je.id
        WHERE jel.account_id = ?
        $dateFilter
      ''', whereArgs);

      final debit = (result.first['debit'] as num).toDouble();
      final credit = (result.first['credit'] as num).toDouble();
      final balance = debit - credit;

      trialBalance.add({
        'code': account.code,
        'account_name': account.name,
        'type': account.type.arabicName,
        'debit': debit,
        'credit': credit,
        'balance': balance.abs(),
        'balance_type': balance >= 0 ? 'مدين' : 'دائن',
      });

      totalDebit += debit;
      totalCredit += credit;
    }

    return {
      'entries': trialBalance,
      'total_debit': totalDebit,
      'total_credit': totalCredit,
    };
  }

  Future<Map<String, dynamic>> getIncomeStatement(
      {required int year, int? month}) async {
    final db = await database;
    final revenues = await db.query('accounts',
        where: 'type = ?', whereArgs: [AccountType.revenue.index]);
    final expenses = await db.query('accounts',
        where: 'type = ?', whereArgs: [AccountType.expense.index]);

    double totalRevenue = 0;
    double totalExpense = 0;
    final revenueItems = <Map<String, dynamic>>[];
    final expenseItems = <Map<String, dynamic>>();

    String dateFilter;
    List<dynamic> whereArgs;
    if (month != null) {
      dateFilter =
          "strftime('%Y', je.date) = ? AND strftime('%m', je.date) = ?";
      whereArgs = [year.toString(), month.toString().padLeft(2, '0')];
    } else {
      dateFilter = "strftime('%Y', je.date) = ?";
      whereArgs = [year.toString()];
    }

    for (final rev in revenues) {
      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(jel.credit_amount - jel.debit_amount), 0) as total
        FROM journal_entry_lines jel
        JOIN journal_entries je ON jel.journal_entry_id = je.id
        WHERE jel.account_id = ? AND $dateFilter
      ''', [rev['id']!, ...whereArgs]);
      final total = (result.first['total'] as num).toDouble();
      if (total != 0) {
        revenueItems.add({'name': rev['name'], 'amount': total});
        totalRevenue += total;
      }
    }

    for (final exp in expenses) {
      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(jel.debit_amount - jel.credit_amount), 0) as total
        FROM journal_entry_lines jel
        JOIN journal_entries je ON jel.journal_entry_id = je.id
        WHERE jel.account_id = ? AND $dateFilter
      ''', [exp['id']!, ...whereArgs]);
      final total = (result.first['total'] as num).toDouble();
      if (total != 0) {
        expenseItems.add({'name': exp['name'], 'amount': total});
        totalExpense += total;
      }
    }

    return {
      'revenues': revenueItems,
      'total_revenue': totalRevenue,
      'expenses': expenseItems,
      'total_expense': totalExpense,
      'net_income': totalRevenue - totalExpense,
    };
  }

  Future<Map<String, dynamic>> getBalanceSheet() async {
    final db = await database;
    final assets = await db.query('accounts',
        where: 'type = ?', whereArgs: [AccountType.asset.index]);
    final liabilities = await db.query('accounts',
        where: 'type = ?', whereArgs: [AccountType.liability.index]);
    final equities = await db.query('accounts',
        where: 'type = ?', whereArgs: [AccountType.equity.index]);

    double totalAssets = 0;
    double totalLiabilities = 0;
    double totalEquity = 0;

    final assetItems = <Map<String, dynamic>>[];
    final liabilityItems = <Map<String, dynamic>>[];
    final equityItems = <Map<String, dynamic>>();

    for (final a in assets) {
      final result = await db.rawQuery(
          'SELECT COALESCE(SUM(debit_amount - credit_amount), 0) as balance FROM journal_entry_lines WHERE account_id = ?',
          [a['id']]);
      final balance =
          (result.first['balance'] as num).toDouble() + (a['balance'] as num).toDouble();
      if (balance != 0) {
        assetItems.add({'name': a['name'], 'amount': balance});
        totalAssets += balance;
      }
    }

    for (final l in liabilities) {
      final result = await db.rawQuery(
          'SELECT COALESCE(SUM(credit_amount - debit_amount), 0) as balance FROM journal_entry_lines WHERE account_id = ?',
          [l['id']]);
      final balance =
          (result.first['balance'] as num).toDouble() + (l['balance'] as num).toDouble();
      if (balance != 0) {
        liabilityItems.add({'name': l['name'], 'amount': balance});
        totalLiabilities += balance;
      }
    }

    for (final e in equities) {
      final result = await db.rawQuery(
          'SELECT COALESCE(SUM(credit_amount - debit_amount), 0) as balance FROM journal_entry_lines WHERE account_id = ?',
          [e['id']]);
      final balance =
          (result.first['balance'] as num).toDouble() + (e['balance'] as num).toDouble();
      if (balance != 0) {
        equityItems.add({'name': e['name'], 'amount': balance});
        totalEquity += balance;
      }
    }

    return {
      'assets': assetItems,
      'total_assets': totalAssets,
      'liabilities': liabilityItems,
      'total_liabilities': totalLiabilities,
      'equities': equityItems,
      'total_equity': totalEquity,
      'total_liabilities_equity': totalLiabilities + totalEquity,
    };
  }

  Future<int> insertCustomer(Customer customer) async {
    final db = await database;
    return await db.insert('customers', customer.toMap()..remove('id'));
  }

  Future<int> updateCustomer(Customer customer) async {
    final db = await database;
    return await db.update('customers', customer.toMap(),
        where: 'id = ?', whereArgs: [customer.id]);
  }

  Future<int> deleteCustomer(int id) async {
    final db = await database;
    return await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Customer>> getCustomers() async {
    final db = await database;
    final maps = await db.query('customers', orderBy: 'name ASC');
    return maps.map((m) => Customer.fromMap(m)).toList();
  }

  Future<int> insertSupplier(Supplier supplier) async {
    final db = await database;
    return await db.insert('suppliers', supplier.toMap()..remove('id'));
  }

  Future<int> updateSupplier(Supplier supplier) async {
    final db = await database;
    return await db.update('suppliers', supplier.toMap(),
        where: 'id = ?', whereArgs: [supplier.id]);
  }

  Future<int> deleteSupplier(int id) async {
    final db = await database;
    return await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Supplier>> getSuppliers() async {
    final db = await database;
    final maps = await db.query('suppliers', orderBy: 'name ASC');
    return maps.map((m) => Supplier.fromMap(m)).toList();
  }

  Future<int> insertInvoice(Invoice invoice) async {
    final db = await database;
    return await db.transaction((txn) async {
      final invoiceId =
          await txn.insert('invoices', invoice.toMap()..remove('id'));
      for (final line in invoice.lines) {
        await txn.insert('invoice_lines', {
          'invoice_id': invoiceId,
          'description': line.description,
          'account_id': line.accountId,
          'quantity': line.quantity,
          'unit_price': line.unitPrice,
          'total': line.total,
        });
      }
      return invoiceId;
    });
  }

  Future<int> updateInvoice(Invoice invoice) async {
    final db = await database;
    return await db.update('invoices', invoice.toMap(),
        where: 'id = ?', whereArgs: [invoice.id]);
  }

  Future<int> deleteInvoice(int id) async {
    final db = await database;
    await db.delete('invoice_lines', where: 'invoice_id = ?', whereArgs: [id]);
    return await db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Invoice>> getInvoices({InvoiceType? type}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    if (type != null) {
      where = 'type = ?';
      whereArgs = [type.index];
    }
    final maps = await db.query('invoices',
        where: where, whereArgs: whereArgs, orderBy: 'date DESC');
    final invoices = <Invoice>[];
    for (final map in maps) {
      final lines = await getInvoiceLines(map['id'] as int);
      invoices.add(Invoice.fromMap(map)..lines..addAll(lines));
    }
    return invoices;
  }

  Future<List<InvoiceLine>> getInvoiceLines(int invoiceId) async {
    final db = await database;
    final maps = await db.query('invoice_lines',
        where: 'invoice_id = ?', whereArgs: [invoiceId]);
    return maps.map((m) => InvoiceLine.fromMap(m)).toList();
  }

  Future<double> getCustomerBalance(int customerId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(total_amount - paid_amount), 0) as balance
      FROM invoices
      WHERE party_id = ? AND party_type = 'customer' AND status != ?
    ''', [customerId, InvoiceStatus.cancelled.index]);
    return (result.first['balance'] as num).toDouble();
  }

  Future<double> getSupplierBalance(int supplierId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(total_amount - paid_amount), 0) as balance
      FROM invoices
      WHERE party_id = ? AND party_type = 'supplier' AND status != ?
    ''', [supplierId, InvoiceStatus.cancelled.index]);
    return (result.first['balance'] as num).toDouble();
  }

  Future<int> insertPayment(Payment payment) async {
    final db = await database;
    return await db.transaction((txn) async {
      final id = await txn.insert('payments', payment.toMap()..remove('id'));
      final sumResult = await txn.rawQuery(
          'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE invoice_id = ?',
          [payment.invoiceId]);
      final totalPaid = (sumResult.first['total'] as num).toDouble();
      await txn.update('invoices',
          {'paid_amount': totalPaid}, where: 'id = ?', whereArgs: [payment.invoiceId]);
      return id;
    });
  }

  Future<Map<String, dynamic>> getDashboardSummary() async {
    final db = await database;
    final salesResult = await db.rawQuery(
        "SELECT COALESCE(SUM(total_amount), 0) as total FROM invoices WHERE type = ? AND strftime('%Y-%m', date) = strftime('%Y-%m', 'now')",
        [InvoiceType.sales.index]);
    final purchaseResult = await db.rawQuery(
        "SELECT COALESCE(SUM(total_amount), 0) as total FROM invoices WHERE type = ? AND strftime('%Y-%m', date) = strftime('%Y-%m', 'now')",
        [InvoiceType.purchase.index]);
    final customerCount =
        await db.rawQuery('SELECT COUNT(*) as count FROM customers');
    final supplierCount =
        await db.rawQuery('SELECT COUNT(*) as count FROM suppliers');
    return {
      'monthly_sales': (salesResult.first['total'] as num).toDouble(),
      'monthly_purchases': (purchaseResult.first['total'] as num).toDouble(),
      'customer_count': customerCount.first['count'] as int,
      'supplier_count': supplierCount.first['count'] as int,
    };
  }
}
