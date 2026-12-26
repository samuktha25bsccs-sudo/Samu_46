import 'package:flutter_test/flutter_test.dart';
import 'package:autiroutine/state/timer_provider.dart';

void main() {
  group('TimerProvider', () {
    test('triggers warning callback once and completion callback at zero', () {
      int warnings = 0;
      int finishes = 0;

      final timer = TimerProvider(
        onWarning: (_, __) => warnings++,
        onFinished: (_) => finishes++,
      );
      timer.setWarningThreshold(2);
      timer.loadCard(cardId: 'card-1', durationMinutes: 1);
      // Fast-forward down to 4 seconds left
      for (var i = 0; i < 56; i++) {
        timer.tick();
      }
      expect(timer.remainingSeconds, 4);
      expect(warnings, 0);

      timer.tick(); // 3
      timer.tick(); // 2 -> warning fires
      expect(warnings, 1);
      expect(timer.isWarning, isTrue);

      timer.tick(); // 1
      expect(warnings, 1);

      timer.tick(); // 0 -> finish fires
      expect(finishes, 1);
      expect(timer.isFinished, isTrue);
      timer.dispose();
    });

    test('addOneMinute extends remaining and total time', () {
      final timer = TimerProvider();
      timer.setPresetMinutes(2);
      expect(timer.remainingSeconds, 120);
      timer.addOneMinute();
      expect(timer.remainingSeconds, 180);
      expect(timer.totalSeconds, 180);
      timer.dispose();
    });

    test('reset restores full duration', () {
      final timer = TimerProvider();
      timer.setPresetMinutes(3);
      timer.tick();
      timer.tick();
      expect(timer.remainingSeconds, 178);
      timer.reset();
      expect(timer.remainingSeconds, 180);
      timer.dispose();
    });
  });
}
