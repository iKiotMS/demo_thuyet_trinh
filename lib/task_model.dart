class Task {
  final String id;
  final String title;
  final bool isDone;
  final String imageUrl;
  final String category;

  Task({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.imageUrl,
    required this.category,
  });

  Task copyWith({
    String? id,
    String? title,
    bool? isDone,
    String? imageUrl,
    String? category,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
    );
  }
}
