import 'package:account_manager/core/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
