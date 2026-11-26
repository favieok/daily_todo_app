
class Task {
  String task;
  DateTime timestamp;
  bool done;

  Task({
    required this.task,
    required this.timestamp,
    required this.done,
  });

  Map<String, dynamic> toMap() {
    return {
      'task': task,
      'timestamp': timestamp,
      'done': done,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      task: map['task'] as String,
      timestamp: map['timestamp'] as DateTime,
      done: map['done'] as bool,
    );
  }
}

