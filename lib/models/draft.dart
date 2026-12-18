class Draft {
  final int? id;
  final String title;
  final String body;
  final String createdAt;
  final bool synced;

  const Draft({
    this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.synced = false,
  });

  // Mengubah objek Draft menjadi Map untuk SQLite.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'created_at': createdAt,
      'synced': synced ? 1 : 0,
    };
  }

  // Mengubah data Map dari SQLite menjadi objek Draft.
  factory Draft.fromMap(Map<String, Object?> map) {
    return Draft(
      id: map['id'] as int?,
      title: map['title'] as String,
      body: map['body'] as String,
      createdAt: map['created_at'] as String,
      synced: (map['synced'] as int) == 1,
    );
  }
}