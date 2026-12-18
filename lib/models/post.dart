
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  // Mengubah JSON dari API menjadi objek Post.
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  // Mengubah objek Post menjadi JSON.
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };

  // Mengubah objek Post menjadi Map untuk SQLite.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
    };
  }

  // Mengubah data SQLite menjadi objek Post.
  factory Post.fromMap(Map<String, Object?> map) {
    return Post(
      userId: map['user_id'] as int,
      id: map['id'] as int,
      title: map['title'] as String,
      body: map['body'] as String,
    );
  }
}