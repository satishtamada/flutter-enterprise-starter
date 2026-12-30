import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart' as date_symbols;

Future<void> initializeDateFormats(Iterable<String> locales) async {
  await Future.wait(locales.map(date_symbols.initializeDateFormatting));
}

String formatDate(DateTime dateTime, {required String locale}) =>
    DateFormat.yMMMd(locale).format(dateTime);

String formatTime(DateTime dateTime, {required String locale}) =>
    DateFormat.jm(locale).format(dateTime);

String formatDateTime(DateTime dateTime, {required String locale}) =>
    DateFormat.yMMMd(locale).add_jm().format(dateTime);
