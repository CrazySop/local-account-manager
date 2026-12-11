import 'package:intl/intl.dart';

String _separator(String locale) => NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;

// Grouping is deliberately unsupported: never silently turn 9,99 into 999.
num? parseAmount(String input, String locale) {
  final text = input.trim();
  final separator = _separator(locale);
  // Keep 9.99 as a keyboard convenience, but never guess what 12.345 means.
  if (separator != '.' && RegExp(r'^[+-]?\d{1,3}\.\d{3}(?:[eE][+-]?\d+)?$').hasMatch(text)) return null;
  final normalized = text.replaceAll(separator, '.');
  if (!RegExp(r'^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$').hasMatch(normalized)) return null;
  final value = num.tryParse(normalized);
  return value != null && value.isFinite ? value : null;
}

String displayAmount(num value, String locale) => value.toString().replaceAll('.', _separator(locale));
