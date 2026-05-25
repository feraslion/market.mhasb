import 'package:intl/intl.dart';

class FormatUtils {
  static final _currencyFormat = NumberFormat('#,##0.00', 'ar');
  static final _dateFormat = DateFormat('yyyy/MM/dd', 'ar');
  static final _dateTimeFormat = DateFormat('yyyy/MM/dd HH:mm', 'ar');

  static String currency(double amount) => _currencyFormat.format(amount);

  static String date(DateTime date) => _dateFormat.format(date);

  static String dateTime(DateTime date) => _dateTimeFormat.format(date);
}
