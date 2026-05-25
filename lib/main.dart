import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/dashboard_screen.dart';
import 'screens/chart_of_accounts_screen.dart';
import 'screens/journal_entry_screen.dart';
import 'screens/general_ledger_screen.dart';
import 'screens/trial_balance_screen.dart';
import 'screens/income_statement_screen.dart';
import 'screens/balance_sheet_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/suppliers_screen.dart';
import 'screens/invoices_screen.dart';
import 'services/localization_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AccountingApp());
}

class AccountingApp extends StatelessWidget {
  const AccountingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'النظام المحاسبي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1565C0),
        brightness: Brightness.light,
        fontFamily: 'Cairo',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    DashboardScreen(onNavigate: (index) => setState(() => _currentIndex = index)),
    const ChartOfAccountsScreen(),
    const JournalEntryScreen(),
    const InvoicesScreen(),
    const CustomersScreen(),
    const SuppliersScreen(),
  ];

  final List<NavigationItem> _navItems = [
    NavigationItem(Icons.dashboard, 'لوحة التحكم'),
    NavigationItem(Icons.account_balance, 'دليل الحسابات'),
    NavigationItem(Icons.book, 'قيود اليومية'),
    NavigationItem(Icons.receipt, 'الفواتير'),
    NavigationItem(Icons.people, 'العملاء'),
    NavigationItem(Icons.person_add, 'الموردين'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_navItems[_currentIndex].title),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'trial_balance':
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const TrialBalanceScreen()));
                  break;
                case 'income_statement':
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const IncomeStatementScreen()));
                  break;
                case 'balance_sheet':
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const BalanceSheetScreen()));
                  break;
                case 'ledger':
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const GeneralLedgerScreen()));
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ledger', child: Text('دفتر الأستاذ')),
              const PopupMenuItem(
                  value: 'trial_balance', child: Text('ميزان المراجعة')),
              const PopupMenuItem(
                  value: 'income_statement', child: Text('قائمة الدخل')),
              const PopupMenuItem(
                  value: 'balance_sheet', child: Text('الميزانية العمومية')),
            ],
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: _navItems
            .map((item) => NavigationDestination(item.icon, item.title))
            .toList(),
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final String title;
  NavigationItem(this.icon, this.title);
}
