/// The kind of connection a user has made.
enum ConnectionType {
  mentor('Mentor'),
  community('Community');

  const ConnectionType(this.label);

  final String label;

  static ConnectionType? fromLabel(String? label) {
    for (final type in values) {
      if (type.label == label) return type;
    }
    return null;
  }
}

/// A saved connection in "My Connections" — a mentor or community the user has
/// engaged with. Extensible to other types later.
class Connection {
  Connection({
    required this.id,
    required this.type,
    required this.targetId,
    this.targetName,
    this.createdAt,
  });

  final String id;
  final ConnectionType type;
  final String targetId;
  final String? targetName;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'targetId': targetId,
      'targetName': targetName,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory Connection.fromJson(Map<String, dynamic> json) {
    return Connection(
      id: json['id'] as String? ?? '',
      type: ConnectionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => ConnectionType.mentor,
      ),
      targetId: json['targetId'] as String? ?? '',
      targetName: json['targetName'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
