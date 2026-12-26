import '../database/database_helper.dart';
import '../models/activity_card.dart';
import '../models/app_settings.dart';
import '../models/completion_log.dart';
import '../models/reward_item.dart';
import '../models/routine.dart';
import '../preferences/settings_storage.dart';

/// Repository facade combining SQLite persistence and SharedPreferences.
class RoutineRepository {
  RoutineRepository({
    required DatabaseHelper db,
    required SettingsStorage prefs,
  })  : _db = db,
        _prefs = prefs;

  final DatabaseHelper _db;
  final SettingsStorage _prefs;

  Future<List<Routine>> loadRoutines() => _db.getAllRoutinesWithChildren();
  Future<void> saveRoutine(Routine routine) => _db.upsertRoutine(routine);
  Future<void> deleteRoutine(String id) => _db.deleteRoutine(id);

  Future<void> saveCard(ActivityCard card) => _db.saveCardWithSteps(card);
  Future<void> deleteCard(String id) => _db.deleteCard(id);
  Future<void> reorderCards(List<ActivityCard> cards) => _db.reorderCards(cards);
  Future<void> setStepDone(String stepId, bool isDone) => _db.setStepDone(stepId, isDone);
  Future<void> setCardCompleted(String cardId, bool completed, {bool markSteps = false}) =>
      _db.setCardCompleted(cardId, completed, markSteps: markSteps);
  Future<void> resetRoutineProgress(String routineId) => _db.resetRoutineProgress(routineId);

  Future<List<RewardItem>> loadRewards() => _db.getAllRewards();
  Future<void> saveReward(RewardItem reward) => _db.upsertReward(reward);
  Future<void> deleteReward(String id) => _db.deleteReward(id);

  Future<List<CompletionLog>> loadLogs() => _db.getRecentLogs();
  Future<void> addLog(CompletionLog log) => _db.insertLog(log);
  Future<void> removeLatestLog(String cardTitle) => _db.deleteLatestLogForTitle(cardTitle);

  AppSettings loadSettings() => _prefs.loadSettings();
  Future<void> saveSettings(AppSettings s) => _prefs.saveSettings(s);

  bool get onboardingComplete => _prefs.onboardingComplete;
  Future<void> setOnboardingComplete() => _prefs.setOnboardingComplete();

  int get stars => _prefs.stars;
  Future<void> setStars(int v) => _prefs.setStars(v);

  int get totalStarsEarned => _prefs.totalStarsEarned;
  Future<void> setTotalStarsEarned(int v) => _prefs.setTotalStarsEarned(v);

  int get streakDays => _prefs.streakDays;
  Future<void> setStreakDays(int v) => _prefs.setStreakDays(v);

  String get lastActiveDate => _prefs.lastActiveDate;
  Future<void> setLastActiveDate(String iso) => _prefs.setLastActiveDate(iso);

  String? get activeRoutineId => _prefs.activeRoutineId;
  Future<void> setActiveRoutineId(String id) => _prefs.setActiveRoutineId(id);

  Future<void> resetAllToDefaults() async {
    await _db.resetAllToDefaults();
    await _prefs.resetCounters();
  }
}
