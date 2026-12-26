/// A single small micro-step inside a picture card activity.
class StepItem {
  const StepItem({
    required this.id,
    required this.cardId,
    required this.text,
    required this.sortOrder,
    this.isDone = false,
  });

  final String id;
  final String cardId;
  final String text;
  final int sortOrder;
  final bool isDone;

  StepItem copyWith({
    String? id,
    String? cardId,
    String? text,
    int? sortOrder,
    bool? isDone,
  }) {
    return StepItem(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      text: text ?? this.text,
      sortOrder: sortOrder ?? this.sortOrder,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'card_id': cardId,
      'text': text,
      'sort_order': sortOrder,
      'is_done': isDone ? 1 : 0,
    };
  }

  factory StepItem.fromMap(Map<String, Object?> map) {
    return StepItem(
      id: map['id'] as String,
      cardId: map['card_id'] as String,
      text: map['text'] as String,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      isDone: ((map['is_done'] as num?)?.toInt() ?? 0) == 1,
    );
  }
}
