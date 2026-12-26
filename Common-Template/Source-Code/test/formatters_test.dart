import 'package:flutter_test/flutter_test.dart';
import 'package:autiroutine/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('formatSeconds outputs padded MM:SS', () {
      expect(Formatters.formatSeconds(0), '00:00');
      expect(Formatters.formatSeconds(5), '00:05');
      expect(Formatters.formatSeconds(65), '01:05');
      expect(Formatters.formatSeconds(600), '10:00');
      expect(Formatters.formatSeconds(-3), '00:00');
    });

    test('greetingForHour picks warm time-of-day greeting', () {
      expect(Formatters.greetingForHour(8, 'Sam'), 'Good morning, Sam');
      expect(Formatters.greetingForHour(14, 'Sam'), 'Good afternoon, Sam');
      expect(Formatters.greetingForHour(19, 'Sam'), 'Good evening, Sam');
      expect(Formatters.greetingForHour(9, ''), 'Good morning');
    });

    test('isoDate formats yyyy-MM-dd', () {
      expect(Formatters.isoDate(DateTime(2026, 12, 24)), '2026-12-24');
    });
  });
}
