import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/task.dart';
import '../services/task_store.dart';
import '../utils/constants.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/task_tile.dart';

enum DayFilter { yesterday, today, tomorrow, custom }

class HomeScreen extends StatefulWidget {
  final AppUser user;
  final TaskStore store;
  const HomeScreen({super.key, required this.user, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DayFilter _dayFilter = DayFilter.today;
  DateTime _customDate = DateTime.now();
  Category? _category; // null = All

  DateTime get _selectedDate {
    final today = DateUtil.dateOnly(DateTime.now());
    switch (_dayFilter) {
      case DayFilter.yesterday:
        return today.subtract(const Duration(days: 1));
      case DayFilter.today:
        return today;
      case DayFilter.tomorrow:
        return today.add(const Duration(days: 1));
      case DayFilter.custom:
        return DateUtil.dateOnly(_customDate);
    }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final label = DateUtil.label(picked);
    setState(() {
      _dayFilter = switch (label) {
        'Today' => DayFilter.today,
        'Yesterday' => DayFilter.yesterday,
        'Tomorrow' => DayFilter.tomorrow,
        _ => DayFilter.custom,
      };
      _customDate = picked;
    });
  }

  Future<void> _openSheet({Task? task}) async {
    final result = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddTaskSheet(task: task, initialDate: _selectedDate),
    );
    if (result == null) return;
    if (task == null) {
      await widget.store.add(result);
    } else {
      await widget.store.update(result);
    }
  }

  Future<void> _delete(Task t) async {
    final index = await widget.store.remove(t);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('"${t.title}" delete ho gaya'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => widget.store.restore(t, index),
        ),
      ));
  }

  Future<void> _copyYesterday() async {
    final today = DateUtil.dateOnly(DateTime.now());
    final n = await widget.store
        .copyDay(today.subtract(const Duration(days: 1)), today);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(n == 0
          ? 'Kal ka koi task nahi tha'
          : '$n tasks kal se aaj copy ho gaye'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final date = _selectedDate;
    final dayTasks = widget.store.forDate(date);
    final visible = _category == null
        ? dayTasks
        : dayTasks.where((t) => t.category == _category).toList();
    final done = dayTasks.where((t) => t.done).length;
    final isToday = _dayFilter == DayFilter.today;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _topBar()),
            SliverToBoxAdapter(child: _dayTabs()),
            SliverToBoxAdapter(
              child: _ProgressCard(
                label: DateUtil.label(date),
                dateText: DateUtil.pretty(date),
                total: dayTasks.length,
                done: done,
              ),
            ),
            SliverToBoxAdapter(
              child: _CategoryFilter(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                child: Row(
                  children: [
                    Text(
                      "${DateUtil.label(date)}'s Tasks",
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${visible.length}',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
            if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  showCopy: isToday && dayTasks.isEmpty,
                  onCopy: _copyYesterday,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (_, i) {
                    final t = visible[i];
                    return Dismissible(
                      key: ValueKey(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.only(right: 24),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _delete(t),
                      child: TaskTile(
                        task: t,
                        onToggle: () => widget.store.toggle(t),
                        onEdit: () => _openSheet(task: t),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _topBar() {
    final firstName = widget.user.name.split(' ').first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_greeting()} 👋',
                    style: const TextStyle(color: AppColors.subtext, fontSize: 14)),
                const SizedBox(height: 2),
                Text(firstName,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text)),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Date chunein',
          ),
          const SizedBox(width: 6),
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary,
            child: Text(widget.user.initials,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _dayTabs() {
    Widget tab(String label, DayFilter f) {
      final active = _dayFilter == f;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _dayFilter = f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.subtext)),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          tab('Yesterday', DayFilter.yesterday),
          tab('Today', DayFilter.today),
          tab('Tomorrow', DayFilter.tomorrow),
          if (_dayFilter == DayFilter.custom)
            tab(DateUtil.short(_customDate), DayFilter.custom),
        ],
      ),
    );
  }
}

// ---------------- Progress Card ----------------

class _ProgressCard extends StatelessWidget {
  final String label;
  final String dateText;
  final int total;
  final int done;
  const _ProgressCard({
    required this.label,
    required this.dateText,
    required this.total,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    final msg = total == 0
        ? 'Koi task nahi'
        : progress == 1
            ? 'Shabash! Sab complete 🎉'
            : '${total - done} tasks baqi hain';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(80),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(dateText, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                Text('$done of $total complete',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(msg,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          SizedBox(
            width: 82,
            height: 82,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, __) => Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: v,
                    strokeWidth: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Text('${(v * 100).round()}%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Category Filter ----------------

class _CategoryFilter extends StatelessWidget {
  final Category? selected;
  final ValueChanged<Category?> onSelected;
  const _CategoryFilter({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip('All', Icons.apps, AppColors.primary, selected == null,
              () => onSelected(null)),
          ...Category.values.map((c) {
            final info = categoryInfo[c]!;
            return _chip(info.name, info.icon, info.color, selected == c,
                () => onSelected(c));
          }),
        ],
      ),
    );
  }

  Widget _chip(
      String label, IconData icon, Color color, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: active ? color : Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: active ? Colors.white : color),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: active ? Colors.white : AppColors.text,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Empty State ----------------

class _EmptyState extends StatelessWidget {
  final bool showCopy;
  final VoidCallback onCopy;
  const _EmptyState({required this.showCopy, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_available, size: 72, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text('Is din koi task nahi',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text('"Add Task" dabayein',
              style: TextStyle(color: Colors.grey.shade500)),
          if (showCopy) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_all),
              label: const Text('Kal ka routine copy karein'),
            ),
          ],
        ],
      ),
    );
  }
}
