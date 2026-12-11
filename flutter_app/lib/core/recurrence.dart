import 'vault_error.dart';

int daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

int calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day)
    .difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime clampedDate(int year, int month, int day) {
  return DateTime(year, month, day.clamp(1, daysInMonth(year, month)));
}

DateTime addMonthsAnchored(DateTime current, int months, DateTime anchor) {
  final zeroBased = current.year * 12 + current.month - 1 + months;
  final year = zeroBased ~/ 12;
  final month = zeroBased % 12 + 1;
  return clampedDate(year, month, anchor.day);
}

DateTime addYearsAnchored(DateTime current, int years, DateTime anchor) {
  final year = current.year + years;
  return clampedDate(year, anchor.month, anchor.day);
}

DateTime? nextOccurrence({
  required DateTime dueDate,
  required String recurrence,
  required int interval,
  DateTime? anchorDate,
}) {
  final step = interval < 1 ? 1 : interval;
  final current = dateOnly(dueDate);
  final anchor = dateOnly(anchorDate ?? dueDate);
  switch (recurrence) {
    case 'none':
      return null;
    case 'daily':
    case 'custom':
      return DateTime(current.year, current.month, current.day + step);
    case 'weekly':
      return DateTime(current.year, current.month, current.day + 7 * step);
    case 'monthly':
      return addMonthsAnchored(current, step, anchor);
    case 'yearly':
      return addYearsAnchored(current, step, anchor);
    default:
      throw const VaultException('暂不支持这条提醒的循环规则，请先编辑循环再完成');
  }
}

String recurrenceLabel(String recurrence, int interval) {
  final step = interval < 1 ? 1 : interval;
  switch (recurrence) {
    case 'none':
      return '不重复';
    case 'daily':
      return step == 1 ? '每天' : '每 $step 天';
    case 'weekly':
      return step == 1 ? '每周' : '每 $step 周';
    case 'monthly':
      return step == 1 ? '每月' : '每 $step 个月';
    case 'yearly':
      return step == 1 ? '每年' : '每 $step 年';
    case 'custom':
      return step == 1 ? '每 1 天' : '每 $step 天';
    default:
      return recurrence;
  }
}

String formatDate(String? isoDate) {
  if (isoDate == null || isoDate.isEmpty) {
    return '';
  }
  return isoDate.length >= 10 ? isoDate.substring(0, 10) : isoDate;
}

final _calendarPrefix = RegExp(r'^([+-]?\d{4,6})-?(\d{2})-?(\d{2})(?=$|[ T])');

DateTime? parseDate(String? value) {
  if (value == null) return null;
  final parts = _calendarPrefix.matchAsPrefix(value);
  if (parts == null) return null;
  // Check the written day before applying a timestamp's UTC offset. Dart
  // otherwise normalizes impossible dates, e.g. February 31 becomes March 2.
  final day = DateTime.tryParse('${parts[0]}T00:00:00Z');
  if (day == null || day.year != int.parse(parts[1]!) ||
      day.month != int.parse(parts[2]!) || day.day != int.parse(parts[3]!)) {
    return null;
  }
  return DateTime.tryParse(value);
}
