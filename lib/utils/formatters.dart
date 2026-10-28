import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
final dateFormat = DateFormat('MMM d, yyyy');
final dateTimeFormat = DateFormat('MMM d • h:mm a');

String money(num value) => currencyFormat.format(value);
String shortDate(DateTime value) => dateFormat.format(value);
String fullDateTime(DateTime value) => dateTimeFormat.format(value);
