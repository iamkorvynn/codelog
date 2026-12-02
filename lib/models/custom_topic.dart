/// User-defined custom topic stored in SQLite.
class CustomTopic {
  const CustomTopic({
    this.id,
    required this.name,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'name': name.trim(),
      'created_at': createdAt.toUtc().millisecondsSinceEpoch,
    };
  }

  factory CustomTopic.fromMap(Map<String, Object?> map) {
    return CustomTopic(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int,
        isUtc: true,
      ).toLocal(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomTopic &&
        other.id == id &&
        other.name == name &&
        other.createdAt.toUtc().millisecondsSinceEpoch ==
            createdAt.toUtc().millisecondsSinceEpoch;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAt.toUtc().millisecondsSinceEpoch);
}
