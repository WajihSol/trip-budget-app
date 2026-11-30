import 'package:intl/intl.dart';

class AppUtils {
  static final NumberFormat currencyFormatter = NumberFormat.simpleCurrency(
    decimalDigits: 0,
  );
  static final DateFormat dateFormatter = DateFormat('MMM d, y');

  static String formatCurrency(double amount) {
    return currencyFormatter.format(amount);
  }

  static String formatDate(DateTime date) {
    return dateFormatter.format(date);
  }
}
