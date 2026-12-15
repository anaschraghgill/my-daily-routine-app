import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../utils/constants.dart';
import 'task_service.dart';

/// App ka central state. Har change ke baad data save hota hai
/// aur screens (ListenableBuilder) khud refresh ho jati hain.
class TaskStore extends ChangeNotifier {
  final String email;
  TaskStore(this.email);

  List<Task> _tasks = [];
  bool loading = true;

  List<Task> get all => List.unmodifiable(_tasks);

  Future<void> load() async {
    _tasks = await TaskService.load(email);
    loading = false;
    notifyListeners();
  }

  Future<void> _commit() async {
    notifyListeners();
    await TaskService.save(email, _tasks);
  }

  List<Task> forDate(DateTime date) {
    final list = _tasks.where((t) => DateUtil.sameDay(t.date, date)).toList();
    list.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      return a.minutes.compareTo(b.minutes);
    });
    return list;
  }

  List<Task> inRange(DateTime from, DateTime to) => _tasks
      .where((t) => !t.date.isBefore(from) && !t.date.isAfter(to))
      .toList();

  Future<void> add(Task t) async {
    _tasks.add(t);
    await _commit();
  }

  Future<void> update(Task t) async {
    final i = _tasks.indexWhere((x) => x.id == t.id);
    if (i != -1) _tasks[i] = t;
    await _commit();
  }

  Future<void> toggle(Task t) async {
    t.done = !t.done;
    await _commit();
  }

  /// Delete karta hai aur index wapas deta hai (Undo ke liye)
  Future<int> remove(Task t) async {
    final i = _tasks.indexWhere((x) => x.id == t.id);
    if (i != -1) _tasks.removeAt(i);
    await _commit();
    return i;
  }

  Future<void> restore(Task t, int index) async {
    _tasks.insert(index.clamp(0, _tasks.length), t);
    await _commit();
  }

  /// Kisi purane din ke tasks aaj ke liye copy kar deta hai
  Future<int> copyDay(DateTime from, DateTime to) async {
    final source = forDate(from);
    var i = 0;
    for (final t in source) {
      _tasks.add(Task(
        id: '${DateTime.now().microsecondsSinceEpoch}_${i++}',
        title: t.title,
        note: t.note,
        category: t.category,
        time: t.time,
        date: to,
      ));
    }
    await _commit();
    return source.length;
  }
}
