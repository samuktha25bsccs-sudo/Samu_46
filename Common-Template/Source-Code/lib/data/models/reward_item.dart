/// A caregiver-defined reward unlocked by earning stars.
class RewardItem {
  const RewardItem({
    required this.id,
    required this.title,
    required this.emoji,
    required this.cost,
    this.description = '',
    this.redeemedCount = 0,
  });

  final String id;
  final String title;
  final String emoji;
  final int cost;
  final String description;
  final int redeemedCount;

  RewardItem copyWith({
    String? id,
    String? title,
    String? emoji,
    int? cost,
    String? description,
    int? redeemedCount,
  }) {
    return RewardItem(
      id: id ?? this.id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      cost: cost ?? this.cost,
      description: description ?? this.description,
      redeemedCount: redeemedCount ?? this.redeemedCount,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'emoji': emoji,
      'cost': cost,
      'description': description,
      'redeemed_count': redeemedCount,
    };
  }

  factory RewardItem.fromMap(Map<String, Object?> map) {
    return RewardItem(
      id: map['id'] as String,
      title: map['title'] as String,
      emoji: (map['emoji'] as String?) ?? '⭐',
      cost: (map['cost'] as num?)?.toInt() ?? 10,
      description: (map['description'] as String?) ?? '',
      redeemedCount: (map['redeemed_count'] as num?)?.toInt() ?? 0,
    );
  }
}
