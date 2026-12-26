import 'dart:async';
import 'package:flutter/foundation.dart';

/// Transition countdown timer engine supporting presets, +1 min cushion,
/// gentle warning triggers, and background ticking across tabs.
class TimerProvider extends ChangeNotifier {
  TimerProvider({
    this.onWarning,
    this.onFinished,
  });

  final void Function(int remainingSeconds, String? cardId)? onWarning;
  final void Function(String? cardId)? onFinished;

  Timer? _ticker;
  String? _linkedCardId;
  int _totalSeconds = 180;
  int _remainingSeconds = 180;
  int _warningThresholdSeconds = 60;
  bool _isRunning = false;
  bool _warningFired = false;
  bool _finishedFired = false;
  bool _isFullscreen = false;

  String? get linkedCardId => _linkedCardId;
  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  int get warningThresholdSeconds => _warningThresholdSeconds;
  bool get isRunning => _isRunning;
  bool get isFullscreen => _isFullscreen;
  bool get isFinished => _remainingSeconds == 0;

  bool get isWarning =>
      !isFinished &&
      _warningThresholdSeconds > 0 &&
      _remainingSeconds <= _warningThresholdSeconds &&
      _totalSeconds > _warningThresholdSeconds;

  double get progressRatio {
    if (_totalSeconds <= 0) return 0;
    return (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);
  }

  void setWarningThreshold(int seconds) {
    _warningThresholdSeconds = seconds;
    _warningFired = false;
    notifyListeners();
  }

  void setFullscreen(bool value) {
    _isFullscreen = value;
    notifyListeners();
  }

  void loadCard({
    required String? cardId,
    required int durationMinutes,
    bool autoResetOnlyIfIdle = false,
  }) {
    if (autoResetOnlyIfIdle && _isRunning) return;
    pause();
    _linkedCardId = cardId;
    final secs = (durationMinutes < 1 ? 1 : durationMinutes) * 60;
    _totalSeconds = secs;
    _remainingSeconds = secs;
    _warningFired = false;
    _finishedFired = false;
    notifyListeners();
  }

  void setPresetMinutes(int minutes) {
    pause();
    final secs = (minutes < 1 ? 1 : minutes) * 60;
    _totalSeconds = secs;
    _remainingSeconds = secs;
    _warningFired = false;
    _finishedFired = false;
    notifyListeners();
  }

  void addOneMinute() {
    _totalSeconds += 60;
    _remainingSeconds += 60;
    _finishedFired = false;
    notifyListeners();
  }

  void reset() {
    pause();
    _remainingSeconds = _totalSeconds;
    _warningFired = false;
    _finishedFired = false;
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _totalSeconds;
      _warningFired = false;
      _finishedFired = false;
    }
    _isRunning = true;
    notifyListeners();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Exposed for deterministic unit testing as well as periodic ticking.
  void tick() {
    if (_remainingSeconds <= 0) {
      pause();
      return;
    }
    _remainingSeconds -= 1;

    if (!_warningFired &&
        _warningThresholdSeconds > 0 &&
        _remainingSeconds == _warningThresholdSeconds &&
        _totalSeconds > _warningThresholdSeconds) {
      _warningFired = true;
      onWarning?.call(_remainingSeconds, _linkedCardId);
    }

    if (_remainingSeconds == 0 && !_finishedFired) {
      _finishedFired = true;
      pause();
      onFinished?.call(_linkedCardId);
      return;
    }

    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
    if (_isRunning) {
      _isRunning = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
