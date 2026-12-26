import 'package:flutter_test/flutter_test.dart';
import 'package:autiroutine/data/models/activity_card.dart';
import 'package:autiroutine/data/models/reward_item.dart';
import 'package:autiroutine/data/models/routine.dart';
import 'package:autiroutine/data/models/step_item.dart';

void main() {
  group('Data models serialization', () {
    test('StepItem round-trips to/from SQLite map', () {
      const step = StepItem(
        id: 's1',
        cardId: 'c1',
        text: 'Wet toothbrush',
        sortOrder: 0,
        isDone: true,
      );
      final restored = StepItem.fromMap(step.toMap());
      expect(restored.id, 's1');
      expect(restored.cardId, 'c1');
      expect(restored.text, 'Wet toothbrush');
      expect(restored.isDone, isTrue);
    });

    test('ActivityCard computes completedStepsCount accurately', () {
      const card = ActivityCard(
        id: 'c1',
        routineId: 'r1',
        title: 'Brush Teeth',
        iconId: 'teeth',
        colorKey: 'teal',
        durationMinutes: 3,
        stars: 2,
        sortOrder: 0,
        steps: [
          StepItem(id: 's1', cardId: 'c1', text: 'One', sortOrder: 0, isDone: true),
          StepItem(id: 's2', cardId: 'c1', text: 'Two', sortOrder: 1, isDone: false),
          StepItem(id: 's3', cardId: 'c1', text: 'Three', sortOrder: 2, isDone: true),
        ],
      );
      expect(card.completedStepsCount, 2);
      final restored = ActivityCard.fromMap(card.toMap(), steps: card.steps);
      expect(restored.title, 'Brush Teeth');
      expect(restored.stars, 2);
      expect(restored.isCompleted, isFalse);
    });

    test('Routine reports progress and allCompleted properly', () {
      const routine = Routine(
        id: 'r1',
        name: 'Morning',
        iconKey: 'sun',
        colorKey: 'honey',
        sortOrder: 0,
        cards: [
          ActivityCard(
            id: 'c1',
            routineId: 'r1',
            title: 'Wake',
            iconId: 'wake',
            colorKey: 'honey',
            durationMinutes: 3,
            stars: 1,
            sortOrder: 0,
            isCompleted: true,
          ),
          ActivityCard(
            id: 'c2',
            routineId: 'r1',
            title: 'Dress',
            iconId: 'clothes',
            colorKey: 'lavender',
            durationMinutes: 5,
            stars: 2,
            sortOrder: 1,
            isCompleted: false,
          ),
        ],
      );
      expect(routine.completedCount, 1);
      expect(routine.totalCount, 2);
      expect(routine.progress, 0.5);
      expect(routine.isAllCompleted, isFalse);
    });

    test('RewardItem round-trips to/from SQLite map', () {
      const reward = RewardItem(
        id: 'rew-1',
        title: 'Park Trip',
        emoji: '🌳',
        cost: 15,
        description: 'Swings and slides',
        redeemedCount: 2,
      );
      final restored = RewardItem.fromMap(reward.toMap());
      expect(restored.title, 'Park Trip');
      expect(restored.cost, 15);
      expect(restored.redeemedCount, 2);
    });
  });
}
