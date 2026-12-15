import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../utils/constants.dart';

/// Har user ke tasks alag key par save hote hain: tasks_<email>
class TaskService {
  static String _key(String email) => 'tasks_$email';

  static Future<List<Task>> load(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(email));
    if (raw == null) {
      final seeded = _seed();
      await save(email, seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> save(String email, List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(email),
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  /// Naye user ke liye pichle 7 din ka routine bana deta hai,
  /// taake Analytics screen par shuru se data nazar aaye.
  static List<Task> _seed() {
    final routine = <(String, String, Category, int, int)>[
      ('Fajr Namaz', '', Category.namaz, 5, 15),
      ('Morning Gym', 'Cardio + weights 45 min', Category.gym, 6, 30),
      ('Flutter Study', 'Semester project par kaam', Category.study, 9, 0),
      ('Zuhr Namaz', '', Category.namaz, 13, 15),
      ('Asr Namaz', '', Category.namaz, 16, 30),
      ('Grocery Shopping', 'Doodh, anday, sabzi, atta', Category.grocery, 17, 30),
      ('Maghrib Namaz', '', Category.namaz, 18, 0),
      ('Isha Namaz', '', Category.namaz, 19, 30),
      ('Revision', 'Class notes dobara parhna', Category.study, 21, 0),
    ];

    final today = DateUtil.dateOnly(DateTime.now());
    final tasks = <Task>[];
    var counter = 0;

    for (var dayOffset = 6; dayOffset >= 0; dayOffset--) {
      final date = today.subtract(Duration(days: dayOffset));
      for (var i = 0; i < routine.length; i++) {
        final r = routine[i];
        // Grocery har din nahi: sirf har teesre din
        if (r.$3 == Category.grocery && dayOffset % 3 != 0) continue;
        // Purane dinon ke kuch tasks complete dikhao (fixed pattern)
        final done = dayOffset > 0 && (i + dayOffset) % 4 != 0;
        tasks.add(Task(
          id: 'seed_${counter++}',
          title: r.$1,
          note: r.$2,
          category: r.$3,
          time: TimeOfDay(hour: r.$4, minute: r.$5),
          date: date,
          done: done,
        ));
      }
    }
    return tasks;
  }
}
