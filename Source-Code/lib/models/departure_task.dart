class DepartureTask {
  const DepartureTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  final bool isDone;

  DepartureTask copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return DepartureTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory DepartureTask.fromJson(Map<String, dynamic> json) => DepartureTask(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'Task',
        isDone: (json['isDone'] as bool?) ?? false,
      );
}
