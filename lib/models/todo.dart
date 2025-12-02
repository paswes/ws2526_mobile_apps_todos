class Todo {
  final String id;
  final String title;
  final DateTime createdAt;
  bool isCompleted;
  final String category;

  Todo({
    required this.id,
    required this.title,
    required this.createdAt,
    this.isCompleted = false,
    this.category = 'General',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
      'category': category,
    };
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      title: json['title'],
      createdAt: DateTime.parse(json['createdAt']),
      isCompleted: json['isCompleted'],
      category: json['category'] ?? 'General',
    );
  }

  Todo copyWith({String? title, bool? isCompleted, String? category}) {
    return Todo(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
    );
  }
}
