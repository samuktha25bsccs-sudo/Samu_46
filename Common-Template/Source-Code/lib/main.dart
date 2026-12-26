import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/utils/feedback_helper.dart';
import 'data/database/database_helper.dart';
import 'data/preferences/settings_storage.dart';
import 'data/repositories/routine_repository.dart';
import 'state/routine_provider.dart';
import 'state/timer_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SettingsStorage.create();
  final repo = RoutineRepository(
    db: DatabaseHelper.instance,
    prefs: prefs,
  );
  final feedback = FeedbackHelper();

  final routineProvider = RoutineProvider(
    repository: repo,
    feedback: feedback,
  );
  await routineProvider.initialize();

  final timerProvider = TimerProvider(
    onWarning: (remaining, _) {
      final s = routineProvider.settings;
      feedback.transitionWarning(soundEnabled: s.soundEnabled);
      final label = remaining >= 60 ? '${remaining ~/ 60} minute' : '$remaining seconds';
      feedback.speak('$label left. Almost time to finish.', enabled: s.voiceEnabled);
    },
    onFinished: (cardId) {
      final s = routineProvider.settings;
      feedback.transitionWarning(soundEnabled: s.soundEnabled);
      final card = routineProvider.findCardById(cardId);
      final name = card?.title ?? 'your activity';
      feedback.speak('Time is up! Great job with $name.', enabled: s.voiceEnabled);
    },
  );
  timerProvider.setWarningThreshold(routineProvider.settings.warningSeconds);
  final initialCard = routineProvider.currentCard;
  if (initialCard != null) {
    timerProvider.loadCard(
      cardId: initialCard.id,
      durationMinutes: initialCard.durationMinutes,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: routineProvider),
        ChangeNotifierProvider.value(value: timerProvider),
      ],
      child: const AutiroutineApp(),
    ),
  );
}
