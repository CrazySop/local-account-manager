import 'package:account_manager/core/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects overflowing calendar components without rejecting leap days or valid UTC offsets', () {
    for (final invalid in ['2024-02-31', '2023-02-29', '2024-00-01', '2024-13-01', '2024-01-00T12:00:00Z']) {
      expect(parseDate(invalid), isNull, reason: invalid);
    }
    expect(parseDate('2024-02-29'), DateTime(2024, 2, 29));
    expect(parseDate('2024-03-01T00:15:00+02:00'), DateTime.utc(2024, 2, 29, 22, 15));
  });

  test('monthly recurrence keeps anchored day after short months', () {
    final anchor = DateTime(2026, 1, 31);
    final first = nextOccurrence(
      dueDate: DateTime(2026, 1, 31),
      recurrence: 'monthly',
      interval: 1,
      anchorDate: anchor,
    );
    expect(first, DateTime(2026, 2, 28));

    final second = nextOccurrence(
      dueDate: first!,
      recurrence: 'monthly',
      interval: 1,
      anchorDate: anchor,
    );
    expect(second, DateTime(2026, 3, 31));
  });

  test('yearly recurrence handles leap day', () {
    final next = nextOccurrence(
      dueDate: DateTime(2024, 2, 29),
      recurrence: 'yearly',
      interval: 1,
      anchorDate: DateTime(2024, 2, 29),
    );
    expect(next, DateTime(2025, 2, 28));
  });

  test('weekly and custom intervals advance by days', () {
    expect(
      nextOccurrence(
        dueDate: DateTime(2026, 1, 1),
        recurrence: 'weekly',
        interval: 2,
      ),
      DateTime(2026, 1, 15),
    );
    expect(
      nextOccurrence(
        dueDate: DateTime(2026, 1, 1),
        recurrence: 'custom',
        interval: 45,
      ),
      DateTime(2026, 2, 15),
    );
  });
}
