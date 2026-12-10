import 'package:intl/intl.dart';

String _separator(String locale) => NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;

// Grouping is deliberately unsupported: never silently turn 9,99 into 999.
num? parseAmount(String input, String locale) {
  final normalized = input.trim().replaceAll(_separator(locale), '.');
  if (!RegExp(r'^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$').hasMatch(normalized)) return null;
  final value = num.tryParse(normalized);
  return value != null && value.isFinite ? value : null;
}

String displayAmount(num value, String locale) => value.toString().replaceAll('.', _separator(locale));
