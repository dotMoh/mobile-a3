import 'package:intl/intl.dart';

final NumberFormat _moneyFormat =
    NumberFormat.currency(symbol: '\$', decimalDigits: 2);
final DateFormat _displayDateFormat = DateFormat('EEE, MMM d, yyyy');
final DateFormat _storageDateFormat = DateFormat('yyyy-MM-dd');

String formatMoney(double amount) => _moneyFormat.format(amount);

String formatDisplayDate(DateTime date) => _displayDateFormat.format(date);

String toStorageDate(DateTime date) => _storageDateFormat.format(date);

DateTime fromStorageDate(String value) => _storageDateFormat.parse(value);

bool exceedsLimit(double amount, double limit) =>
    (amount * 100).round() > (limit * 100).round();
