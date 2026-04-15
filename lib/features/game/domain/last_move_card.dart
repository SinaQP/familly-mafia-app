class LastMoveCard {
  const LastMoveCard({
    required this.id,
    required this.label,
    required this.title,
    required this.revealed,
  });

  final int id;
  final String label;
  final String title;
  final bool revealed;

  LastMoveCard copyWith({
    int? id,
    String? label,
    String? title,
    bool? revealed,
  }) {
    return LastMoveCard(
      id: id ?? this.id,
      label: label ?? this.label,
      title: title ?? this.title,
      revealed: revealed ?? this.revealed,
    );
  }

  factory LastMoveCard.fromJson(Map<String, dynamic> json) {
    return LastMoveCard(
      id: json['id'] as int? ?? 0,
      label: json['label'] as String? ?? '',
      title: json['title'] as String? ?? '',
      revealed: json['revealed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'title': title,
      'revealed': revealed,
    };
  }
}
