import 'package:core_utils/core_utils.dart';
import 'package:test/test.dart';

void main() {
  final sampleDate = DateTime(2024, 1, 5, 16, 7);

  setUpAll(() => initializeDateFormats(['en', 'hi']));

  test('formats a date using the requested locale', () {
    expect(formatDate(sampleDate, locale: 'en'), 'Jan 5, 2024');
    expect(formatDate(sampleDate, locale: 'hi'), contains('2024'));
    expect(formatDate(sampleDate, locale: 'hi'), isNot('Jan 5, 2024'));
  });

  test('formats a time using the requested locale', () {
    expect(formatTime(sampleDate, locale: 'en'), '4:07\u202fPM');
    expect(formatTime(sampleDate, locale: 'hi'), isNotEmpty);
    expect(formatTime(sampleDate, locale: 'hi'), isNot('4:07 PM'));
  });

  test('formats date and time together using the requested locale', () {
    expect(
      formatDateTime(sampleDate, locale: 'en'),
      'Jan 5, 2024 4:07\u202fPM',
    );
    expect(formatDateTime(sampleDate, locale: 'hi'), contains('2024'));
    expect(
      formatDateTime(sampleDate, locale: 'hi'),
      isNot('Jan 5, 2024 4:07 PM'),
    );
  });
}
