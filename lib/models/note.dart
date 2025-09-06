/// Model class representing a Note
class Note {
  final String id; // Unique identifier for the note
  String title; // Note title
  String content; // Note content/body
  DateTime updatedAt; // Last updated timestamp

  // Constructor
  Note({
    required this.id,
    required this.title,
    required this.content,
    DateTime? updatedAt,
  }) : updatedAt =
           updatedAt ?? DateTime.now(); // If no date provided, use current time

  // Factory constructor to create a Note from a Map (useful for JSON / SharedPreferences)
  factory Note.fromMap(Map<String, dynamic> m) => Note(
    id: m['id'] as String,
    title: m['title'] as String,
    content: m['content'] as String,
    updatedAt: DateTime.parse(m['updatedAt'] as String),
  );

  // Convert Note to a Map (for saving to JSON / SharedPreferences)
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'updatedAt': updatedAt.toIso8601String(),
  };
}
