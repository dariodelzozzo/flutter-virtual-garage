import 'package:flutter_test/flutter_test.dart';
import 'package:virtual_garage/domain/amount.dart';
import 'package:virtual_garage/domain/due_status.dart';

void main() {
  test('the due status depends on the current day', () {
    final today = DateTime(2026, 12, 16, 23, 59);
    DueStatus status(DateTime? date) => dueStatusOf(date, today: today);

    expect(status(null), DueStatus.none);
    expect(status(DateTime(2026, 12, 15)), DueStatus.expired);
    // On the day itself the document is still valid.
    expect(status(DateTime(2026, 12, 16)), DueStatus.expiringSoon);
    expect(status(DateTime(2027, 1, 15)), DueStatus.expiringSoon);
    expect(status(DateTime(2027, 1, 16)), DueStatus.valid);
  });

  test('the days left are correct when the clock changes', () {
    // In Italy the clock changes on March 28 and on October 31, 2027.
    expect(daysUntil(DateTime(2027, 3, 29), today: DateTime(2027, 3, 27)), 2);
    expect(daysUntil(DateTime(2027, 11, 1), today: DateTime(2027, 10, 30)), 2);
  });

  test('a renewal is proposed one year later', () {
    expect(oneYearAfter(DateTime(2026, 12, 31)), DateTime(2027, 12, 31));
    expect(oneYearAfter(DateTime(2027, 2, 28)), DateTime(2028, 2, 28));
    // There is no February 29 in 2029: the last day of February is used.
    expect(oneYearAfter(DateTime(2028, 2, 29)), DateTime(2029, 2, 28));
  });

  test('an amount is converted to cents', () {
    expect(parseAmountCents('450'), 45000);
    expect(parseAmountCents(' 450,5 '), 45050);
    expect(parseAmountCents('450.05'), 45005);
    expect(parseAmountCents('0,99'), 99);
  });

  test('an unclear amount is refused', () {
    // "1.200" could be 1200 or 1.2: better to ask than to guess.
    for (final text in ['', 'abc', '-5', '1.200', '1.200,50', '450,', ',5']) {
      expect(parseAmountCents(text), isNull, reason: text);
    }
  });

  test('an amount is written in the language of the phone', () {
    expect(formatAmountCents(45050, 'it'), '450,50');
    expect(formatAmountCents(45050, 'en'), '450.50');
    expect(formatAmountCents(5, 'it'), '0,05');
  });

  test('an amount can be written and read back without changes', () {
    for (final cents in [0, 1, 99, 45050, 120000, 99999999999]) {
      expect(parseAmountCents(formatAmountCents(cents, 'it')), cents);
    }
  });
}
