import 'step_item.dart';

/// A visual picture card representing one predictable activity in a routine.
class ActivityCard {
  const ActivityCard({
    required this.id,
    required this.routineId,
    required this.title,
    required this.iconId,
    required this.colorKey,
    required this.durationMinutes,
    required this.stars,
    required this.sortOrder,
    this.timeLabel = '',
    this.note = '',
    this.isCompleted = false,
    this.steps = const [],
  });

  final String id;
  final String routineId;
  final String title;
  final String iconId;
  final String colorKey;
  final int durationMinutes;
  final int stars;
  final int sortOrder;
  final String timeLabel;
  final String note;
  final bool isCompleted;
  final List<StepItem> steps;

  int get completedStepsCount => steps.where((s) => s.isDone).length;

  ActivityCard copyWith({
    String? id,
    String? routineId,
    String? title,
    String? iconId,
    String? colorKey,
    int? durationMinutes,
    int? stars,
    int? sortOrder,
    String? timeLabel,
    String? note,
    bool? isCompleted,
    List<StepItem>? steps,
  }) {
    return ActivityCard(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      title: title ?? this.title,
      iconId: iconId ?? this.iconId,
      colorKey: colorKey ?? this.colorKey,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      stars: stars ?? this.stars,
      sortOrder: sortOrder ?? this.sortOrder,
      timeLabel: timeLabel ?? this.timeLabel,
      note: note ?? this.note,
      isCompleted: isCompleted ?? this.isCompleted,
      steps: steps ?? this.steps,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'routine_id': routineId,
      'title': title,
      'icon_id': iconId,
      'color_key': colorKey,
      'duration_minutes': durationMinutes,
      'stars': stars,
      'sort_order': sortOrder,
      'time_label': timeLabel,
      'note': note,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory ActivityCard.fromMap(
    Map<String, Object?> map, {
    List<StepItem> steps = const [],
  }) {
    return ActivityCard(
      id: map['id'] as String,
      routineId: map['routine_id'] as String,
      title: map['title'] as String,
      iconId: (map['icon_id'] as String?) ?? 'wake',
      colorKey: (map['color_key'] as String?) ?? 'teal',
      durationMinutes: (map['duration_minutes'] as num?)?.toInt() ?? 5,
      stars: (map['stars'] as num?)?.toInt() ?? 1,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      timeLabel: (map['time_label'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
      isCompleted: ((map['is_completed'] as num?)?.toInt() ?? 0) == 1,
      steps: steps,
    );
  }
}
