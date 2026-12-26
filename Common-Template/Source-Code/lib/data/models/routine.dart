import 'activity_card.dart';

/// A named daily routine (e.g., Morning Ready, After School, Calm Bedtime).
class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorKey,
    required this.sortOrder,
    this.description = '',
    this.cards = const [],
  });

  final String id;
  final String name;
  final String iconKey;
  final String colorKey;
  final int sortOrder;
  final String description;
  final List<ActivityCard> cards;

  int get completedCount => cards.where((c) => c.isCompleted).length;
  int get totalCount => cards.length;
  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;
  bool get isAllCompleted => totalCount > 0 && completedCount == totalCount;

  Routine copyWith({
    String? id,
    String? name,
    String? iconKey,
    String? colorKey,
    int? sortOrder,
    String? description,
    List<ActivityCard>? cards,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      sortOrder: sortOrder ?? this.sortOrder,
      description: description ?? this.description,
      cards: cards ?? this.cards,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
      'color_key': colorKey,
      'sort_order': sortOrder,
      'description': description,
    };
  }

  factory Routine.fromMap(
    Map<String, Object?> map, {
    List<ActivityCard> cards = const [],
  }) {
    return Routine(
      id: map['id'] as String,
      name: map['name'] as String,
      iconKey: (map['icon_key'] as String?) ?? 'sun',
      colorKey: (map['color_key'] as String?) ?? 'teal',
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      description: (map['description'] as String?) ?? '',
      cards: cards,
    );
  }
}
