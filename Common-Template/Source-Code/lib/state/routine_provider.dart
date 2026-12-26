import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/feedback_helper.dart';
import '../core/utils/formatters.dart';
import '../data/database/seed_data.dart';
import '../data/models/activity_card.dart';
import '../data/models/app_settings.dart';
import '../data/models/completion_log.dart';
import '../data/models/reward_item.dart';
import '../data/models/routine.dart';
import '../data/models/step_item.dart';
import '../data/repositories/routine_repository.dart';

/// Feedback payload emitted when completing a card, routine, or claiming a reward.
class CelebrationEvent {
  const CelebrationEvent({
    required this.title,
    required this.message,
    required this.emoji,
    this.starsEarned,
    this.isReward = false,
  });

  final String title;
  final String message;
  final String emoji;
  final int? starsEarned;
  final bool isReward;
}

/// Central ChangeNotifier orchestrating offline SQLite routines, cards, rewards, and settings.
class RoutineProvider extends ChangeNotifier {
  RoutineProvider({
    required RoutineRepository repository,
    required FeedbackHelper feedback,
  })  : _repo = repository,
        _feedback = feedback;

  final RoutineRepository _repo;
  final FeedbackHelper _feedback;
  final Uuid _uuid = const Uuid();
  final Random _random = Random();

  bool _isLoading = true;
  List<Routine> _routines = [];
  List<RewardItem> _rewards = [];
  List<CompletionLog> _logs = [];
  AppSettings _settings = const AppSettings();
  String _activeRoutineId = '';
  int _stars = 0;
  int _totalStarsEarned = 0;
  int _streakDays = 1;

  bool get isLoading => _isLoading;
  List<Routine> get routines => List.unmodifiable(_routines);
  List<RewardItem> get rewards => List.unmodifiable(_rewards);
  List<CompletionLog> get logs => List.unmodifiable(_logs);
  AppSettings get settings => _settings;
  int get stars => _stars;
  int get totalStarsEarned => _totalStarsEarned;
  int get streakDays => _streakDays;
  bool get onboardingComplete => _repo.onboardingComplete;

  FeedbackHelper get feedback => _feedback;

  Routine? get activeRoutine {
    if (_routines.isEmpty) return null;
    return _routines.firstWhere(
      (r) => r.id == _activeRoutineId,
      orElse: () => _routines.first,
    );
  }

  ActivityCard? get currentCard {
    final routine = activeRoutine;
    if (routine == null) return null;
    for (final card in routine.cards) {
      if (!card.isCompleted) return card;
    }
    return null;
  }

  ActivityCard? get nextCard {
    final routine = activeRoutine;
    if (routine == null) return null;
    final idx = routine.cards.indexWhere((c) => !c.isCompleted);
    if (idx == -1 || idx + 1 >= routine.cards.length) return null;
    return routine.cards[idx + 1];
  }

  List<CompletionLog> get todayLogs {
    final today = Formatters.isoDate(DateTime.now());
    return _logs.where((l) => l.dateIso == today).toList();
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _settings = _repo.loadSettings();
    _stars = _repo.stars;
    _totalStarsEarned = _repo.totalStarsEarned;
    _streakDays = _repo.streakDays;

    await _updateDailyStreak();

    _routines = await _repo.loadRoutines();
    _rewards = await _repo.loadRewards();
    _logs = await _repo.loadLogs();

    final savedRoutineId = _repo.activeRoutineId;
    if (savedRoutineId != null && _routines.any((r) => r.id == savedRoutineId)) {
      _activeRoutineId = savedRoutineId;
    } else if (_routines.isNotEmpty) {
      _activeRoutineId = _routines.first.id;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _updateDailyStreak() async {
    final today = DateTime.now();
    final todayIso = Formatters.isoDate(today);
    final lastIso = _repo.lastActiveDate;
    if (lastIso != todayIso) {
      final parsed = DateTime.tryParse(lastIso);
      if (parsed != null) {
        final diff = DateTime(today.year, today.month, today.day)
            .difference(DateTime(parsed.year, parsed.month, parsed.day))
            .inDays;
        if (diff == 1) {
          _streakDays += 1;
        } else if (diff > 1) {
          _streakDays = 1;
        }
      }
      await _repo.setStreakDays(_streakDays);
      await _repo.setLastActiveDate(todayIso);
    }
  }

  // ---------------------------------------------------------------------------
  // Navigation & Settings
  // ---------------------------------------------------------------------------
  Future<void> selectRoutine(String routineId) async {
    if (_activeRoutineId == routineId) return;
    _activeRoutineId = routineId;
    await _repo.setActiveRoutineId(routineId);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _repo.saveSettings(updated);
    notifyListeners();
  }

  Future<void> setOnboardingComplete() => _repo.setOnboardingComplete();

  // ---------------------------------------------------------------------------
  // Steps & Completion
  // ---------------------------------------------------------------------------
  Future<void> toggleStep(String routineId, String cardId, String stepId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final cIdx = routine.cards.indexWhere((c) => c.id == cardId);
    if (cIdx == -1) return;
    final card = routine.cards[cIdx];
    final sIdx = card.steps.indexWhere((s) => s.id == stepId);
    if (sIdx == -1) return;

    final current = card.steps[sIdx];
    final toggled = current.copyWith(isDone: !current.isDone);

    final updatedSteps = List<StepItem>.from(card.steps)..[sIdx] = toggled;
    final updatedCards = List<ActivityCard>.from(routine.cards)
      ..[cIdx] = card.copyWith(steps: updatedSteps);
    _routines[rIdx] = routine.copyWith(cards: updatedCards);
    notifyListeners();

    await _repo.setStepDone(stepId, toggled.isDone);
    if (toggled.isDone) {
      await _feedback.stepComplete(soundEnabled: _settings.soundEnabled);
      await _feedback.speak('Done: ${toggled.text}', enabled: _settings.voiceEnabled);
    }
  }

  Future<CelebrationEvent?> completeCard(String routineId, String cardId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return null;
    final routine = _routines[rIdx];
    final cIdx = routine.cards.indexWhere((c) => c.id == cardId);
    if (cIdx == -1) return null;
    final card = routine.cards[cIdx];
    if (card.isCompleted) return null;

    final doneSteps = card.steps.map((s) => s.copyWith(isDone: true)).toList();
    final updatedCard = card.copyWith(isCompleted: true, steps: doneSteps);
    final updatedCards = List<ActivityCard>.from(routine.cards)..[cIdx] = updatedCard;
    final updatedRoutine = routine.copyWith(cards: updatedCards);
    _routines[rIdx] = updatedRoutine;

    final earned = card.stars < 1 ? 1 : card.stars;
    final allDone = updatedRoutine.isAllCompleted;
    final bonus = allDone ? 3 : 0;

    _stars += earned + bonus;
    _totalStarsEarned += earned + bonus;

    final now = DateTime.now();
    final log = CompletionLog(
      id: _uuid.v4(),
      cardTitle: card.title,
      routineName: routine.name,
      iconId: card.iconId,
      colorKey: card.colorKey,
      starsEarned: earned,
      dateIso: Formatters.isoDate(now),
      timeLabel: Formatters.friendlyTime(now),
    );
    _logs = [log, ..._logs];

    notifyListeners();

    await _repo.setCardCompleted(card.id, true, markSteps: true);
    await _repo.setStars(_stars);
    await _repo.setTotalStarsEarned(_totalStarsEarned);
    await _repo.addLog(log);

    await _feedback.celebrate(soundEnabled: _settings.soundEnabled);

    if (allDone) {
      final msg = 'Every picture card is finished! Bonus $bonus stars added!';
      await _feedback.speak('Hooray! You finished ${routine.name}!', enabled: _settings.voiceEnabled);
      return CelebrationEvent(
        title: '${routine.name} Complete!',
        message: msg,
        emoji: '🎉⭐',
        starsEarned: earned + bonus,
      );
    }

    final praise = SeedData.praiseMessages[_random.nextInt(SeedData.praiseMessages.length)];
    await _feedback.speak('$praise You finished ${card.title}!', enabled: _settings.voiceEnabled);
    return CelebrationEvent(
      title: praise,
      message: 'You finished "${card.title}"!',
      emoji: '⭐🌟',
      starsEarned: earned,
    );
  }

  Future<void> undoCardCompletion(String routineId, String cardId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final cIdx = routine.cards.indexWhere((c) => c.id == cardId);
    if (cIdx == -1) return;
    final card = routine.cards[cIdx];
    if (!card.isCompleted) return;

    final updatedCards = List<ActivityCard>.from(routine.cards)
      ..[cIdx] = card.copyWith(isCompleted: false);
    _routines[rIdx] = routine.copyWith(cards: updatedCards);

    final deducted = card.stars < 1 ? 1 : card.stars;
    _stars = (_stars - deducted).clamp(0, 99999);
    _totalStarsEarned = (_totalStarsEarned - deducted).clamp(0, 99999);

    final logIdx = _logs.indexWhere((l) => l.cardTitle == card.title);
    if (logIdx != -1) {
      _logs = List<CompletionLog>.from(_logs)..removeAt(logIdx);
    }

    notifyListeners();

    await _repo.setCardCompleted(card.id, false);
    await _repo.setStars(_stars);
    await _repo.setTotalStarsEarned(_totalStarsEarned);
    await _repo.removeLatestLog(card.title);
  }

  Future<void> resetRoutineProgress(String routineId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final resetCards = routine.cards
        .map(
          (c) => c.copyWith(
            isCompleted: false,
            steps: c.steps.map((s) => s.copyWith(isDone: false)).toList(),
          ),
        )
        .toList();
    _routines[rIdx] = routine.copyWith(cards: resetCards);
    notifyListeners();

    await _repo.resetRoutineProgress(routineId);
  }

  // ---------------------------------------------------------------------------
  // Caregiver CRUD — Routines
  // ---------------------------------------------------------------------------
  Future<void> saveRoutine({
    String? id,
    required String name,
    required String description,
    required String iconKey,
    required String colorKey,
  }) async {
    final existingIdx = id == null ? -1 : _routines.indexWhere((r) => r.id == id);
    if (existingIdx != -1) {
      final updated = _routines[existingIdx].copyWith(
        name: name.trim(),
        description: description.trim(),
        iconKey: iconKey,
        colorKey: colorKey,
      );
      _routines[existingIdx] = updated;
      await _repo.saveRoutine(updated);
    } else {
      final created = Routine(
        id: _uuid.v4(),
        name: name.trim(),
        description: description.trim(),
        iconKey: iconKey,
        colorKey: colorKey,
        sortOrder: _routines.length,
        cards: const [],
      );
      _routines = [..._routines, created];
      _activeRoutineId = created.id;
      await _repo.saveRoutine(created);
      await _repo.setActiveRoutineId(created.id);
    }
    notifyListeners();
  }

  Future<void> deleteRoutine(String routineId) async {
    if (_routines.length <= 1) return;
    _routines = _routines.where((r) => r.id != routineId).toList();
    if (_activeRoutineId == routineId) {
      _activeRoutineId = _routines.first.id;
      await _repo.setActiveRoutineId(_activeRoutineId);
    }
    notifyListeners();
    await _repo.deleteRoutine(routineId);
  }

  // ---------------------------------------------------------------------------
  // Caregiver CRUD — Picture Cards
  // ---------------------------------------------------------------------------
  Future<void> saveCard(ActivityCard card) async {
    final rIdx = _routines.indexWhere((r) => r.id == card.routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final cIdx = routine.cards.indexWhere((c) => c.id == card.id);
    final updatedCards = List<ActivityCard>.from(routine.cards);

    final normalized = card.copyWith(
      sortOrder: cIdx == -1 ? updatedCards.length : card.sortOrder,
    );

    if (cIdx == -1) {
      updatedCards.add(normalized);
    } else {
      updatedCards[cIdx] = normalized;
    }

    _routines[rIdx] = routine.copyWith(cards: updatedCards);
    notifyListeners();
    await _repo.saveCard(normalized);
  }

  Future<void> deleteCard(String routineId, String cardId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final updatedCards = routine.cards.where((c) => c.id != cardId).toList();
    _routines[rIdx] = routine.copyWith(cards: updatedCards);
    notifyListeners();
    await _repo.deleteCard(cardId);
  }

  Future<void> duplicateCard(String routineId, String cardId) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    final cIdx = routine.cards.indexWhere((c) => c.id == cardId);
    if (cIdx == -1) return;
    final original = routine.cards[cIdx];
    final newCardId = _uuid.v4();
    final copy = original.copyWith(
      id: newCardId,
      title: '${original.title} (Copy)',
      isCompleted: false,
      sortOrder: cIdx + 1,
      steps: List.generate(
        original.steps.length,
        (i) => StepItem(
          id: _uuid.v4(),
          cardId: newCardId,
          text: original.steps[i].text,
          sortOrder: i,
        ),
      ),
    );
    final updatedCards = List<ActivityCard>.from(routine.cards)..insert(cIdx + 1, copy);
    final reindexed = List.generate(
      updatedCards.length,
      (i) => updatedCards[i].copyWith(sortOrder: i),
    );
    _routines[rIdx] = routine.copyWith(cards: reindexed);
    notifyListeners();

    await _repo.saveCard(copy);
    await _repo.reorderCards(reindexed);
  }

  Future<void> moveCard(String routineId, int oldIndex, int newIndex) async {
    final rIdx = _routines.indexWhere((r) => r.id == routineId);
    if (rIdx == -1) return;
    final routine = _routines[rIdx];
    if (newIndex < 0 || newIndex >= routine.cards.length || oldIndex == newIndex) {
      return;
    }
    final list = List<ActivityCard>.from(routine.cards);
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    final reindexed = List.generate(
      list.length,
      (i) => list[i].copyWith(sortOrder: i),
    );
    _routines[rIdx] = routine.copyWith(cards: reindexed);
    notifyListeners();
    await _repo.reorderCards(reindexed);
  }

  // ---------------------------------------------------------------------------
  // Rewards CRUD & Redemption
  // ---------------------------------------------------------------------------
  Future<CelebrationEvent?> redeemReward(String rewardId) async {
    final idx = _rewards.indexWhere((r) => r.id == rewardId);
    if (idx == -1) return null;
    final reward = _rewards[idx];
    if (_stars < reward.cost) return null;

    _stars -= reward.cost;
    final updated = reward.copyWith(redeemedCount: reward.redeemedCount + 1);
    _rewards = List<RewardItem>.from(_rewards)..[idx] = updated;
    notifyListeners();

    await _repo.setStars(_stars);
    await _repo.saveReward(updated);
    await _feedback.celebrate(soundEnabled: _settings.soundEnabled);
    await _feedback.speak('Reward unlocked! Time for ${reward.title}!', enabled: _settings.voiceEnabled);

    return CelebrationEvent(
      title: 'Reward Unlocked!',
      message: 'Show your caregiver: "${reward.title}"',
      emoji: reward.emoji,
      isReward: true,
    );
  }

  Future<void> saveReward(RewardItem reward) async {
    final idx = _rewards.indexWhere((r) => r.id == reward.id);
    if (idx == -1) {
      _rewards = [..._rewards, reward];
    } else {
      _rewards = List<RewardItem>.from(_rewards)..[idx] = reward;
    }
    _rewards.sort((a, b) => a.cost.compareTo(b.cost));
    notifyListeners();
    await _repo.saveReward(reward);
  }

  Future<void> deleteReward(String rewardId) async {
    _rewards = _rewards.where((r) => r.id != rewardId).toList();
    notifyListeners();
    await _repo.deleteReward(rewardId);
  }

  Future<void> resetAllToDefaults() async {
    await _repo.resetAllToDefaults();
    await initialize();
  }

  ActivityCard? findCardById(String? cardId) {
    if (cardId == null) return null;
    for (final routine in _routines) {
      for (final card in routine.cards) {
        if (card.id == cardId) return card;
      }
    }
    return null;
  }

  String newId() => _uuid.v4();
}
