class Task {
  Task({required this.id, required this.title, required this.due, this.done = false});
  final int id;
  String title;
  DateTime due;
  bool done;

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'due': due.toIso8601String(), 'done': done};

  factory Task.fromJson(Map<String, dynamic> j) => Task(
      id: j['id'], title: j['title'], due: DateTime.parse(j['due']), done: j['done']);
}
