import 'package:flutter/material.dart';

import '../utils/constants.dart';

class Task {
  final String id;
  String title;
  String note;
  Category category;
  TimeOfDay time;
  DateTime date;
  bool done;

  // Non-invasive helper getters and methods that do not affect existing behavior.
  String get formattedTime {
    final hour24 = time.hour.toString().padLeft(2, '0');
    final minute24 = time.minute.toString().padLeft(2, '0');
    return '$hour24:$minute24';
  }

  bool get hasNote => note.trim().isNotEmpty;

  Task({
    String? id,
    required this.title,
    this.note = '',
    required this.category,
    required this.time,
    required DateTime date,
    this.done = false,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        date = DateUtil.dateOnly(date);

  int get minutes => time.hour * 60 + time.minute;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'category': category.name,
        'hour': time.hour,
        'minute': time.minute,
        'date': DateUtil.key(date),
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        title: j['title'] as String,
        note: (j['note'] ?? '') as String,
        category: Category.values.firstWhere(
          (c) => c.name == j['category'],
          orElse: () => Category.personal,
        ),
        time: TimeOfDay(hour: j['hour'] as int, minute: j['minute'] as int),
        date: DateTime.parse(j['date'] as String),
        done: (j['done'] ?? false) as bool,
      );

  @override
  String toString() =>
      'Task(id: $id, title: $title, date: ${DateUtil.key(date)}, done: $done)';
}