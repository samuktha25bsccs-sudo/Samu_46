/// Historical record of a completed picture card activity.
class CompletionLog {
  const CompletionLog({
    required this.id,
    required this.cardTitle,
    required this.routineName,
    required this.iconId,
    required this.colorKey,
    required this.starsEarned,
    required this.dateIso,
    required this.timeLabel,
  });

  final String id;
  final String cardTitle;
  final String routineName;
  final String iconId;
  final String colorKey;
  final int starsEarned;
  final String dateIso;
  final String timeLabel;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'card_title': cardTitle,
      'routine_name': routineName,
      'icon_id': iconId,
      'color_key': colorKey,
      'stars_earned': starsEarned,
      'date_iso': dateIso,
      'time_label': timeLabel,
    };
  }

  factory CompletionLog.fromMap(Map<String, Object?> map) {
    return CompletionLog(
      id: map['id'] as String,
      cardTitle: map['card_title'] as String,
      routineName: (map['routine_name'] as String?) ?? '',
      iconId: (map['icon_id'] as String?) ?? 'star',
      colorKey: (map['color_key'] as String?) ?? 'teal',
      starsEarned: (map['stars_earned'] as num?)?.toInt() ?? 1,
      dateIso: map['date_iso'] as String,
      timeLabel: (map['time_label'] as String?) ?? '',
    );
  }
}
