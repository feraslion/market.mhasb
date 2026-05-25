import 'package:flutter/material.dart';

class AppStrings {
  static const Map<String, Map<String, String>> _strings = {
    'ar': {
      'app_name': 'النظام المحاسبي',
      'dashboard': 'لوحة التحكم',
      'chart_of_accounts': 'دليل الحسابات',
      'journal_entries': 'قيود اليومية',
      'general_ledger': 'دفتر الأستاذ',
      'trial_balance': 'ميزان المراجعة',
      'income_statement': 'قائمة الدخل',
      'balance_sheet': 'الميزانية العمومية',
      'invoices': 'الفواتير',
      'customers': 'العملاء',
      'suppliers': 'الموردين',
      'add': 'إضافة',
      'edit': 'تعديل',
      'delete': 'حذف',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'search': 'بحث',
      'code': 'كود',
      'name': 'الاسم',
      'type': 'النوع',
      'balance': 'الرصيد',
      'amount': 'المبلغ',
      'date': 'التاريخ',
      'description': 'البيان',
      'debit': 'مدين',
      'credit': 'دائن',
      'total': 'الإجمالي',
    },
    'en': {
      'app_name': 'Accounting System',
      'dashboard': 'Dashboard',
      'chart_of_accounts': 'Chart of Accounts',
      'journal_entries': 'Journal Entries',
      'general_ledger': 'General Ledger',
      'trial_balance': 'Trial Balance',
      'income_statement': 'Income Statement',
      'balance_sheet': 'Balance Sheet',
      'invoices': 'Invoices',
      'customers': 'Customers',
      'suppliers': 'Suppliers',
      'add': 'Add',
      'edit': 'Edit',
      'delete': 'Delete',
      'save': 'Save',
      'cancel': 'Cancel',
      'search': 'Search',
      'code': 'Code',
      'name': 'Name',
      'type': 'Type',
      'balance': 'Balance',
      'amount': 'Amount',
      'date': 'Date',
      'description': 'Description',
      'debit': 'Debit',
      'credit': 'Credit',
      'total': 'Total',
    },
  };

  static String get(String key, BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return _strings[locale]?[key] ?? _strings['ar']?[key] ?? key;
  }
}
