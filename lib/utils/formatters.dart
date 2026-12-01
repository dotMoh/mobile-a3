import 'package:intl/intl.dart';

final NumberFormat _moneyFormat =
    NumberFormat.currency(symbol: '\$', decimalDigits: 2);

String formatMoney(double amount) => _moneyFormat.format(amount);
