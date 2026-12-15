import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/task_store.dart';
import '../utils/constants.dart';

enum Period { week, month }

class AnalyticsScreen extends StatefulWidget {
  final TaskStore store;
  const AnalyticsScreen({super.key, required this.store});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Period _period = Period.week;

  int get _days => _period == Period.week ? 7 : 30;

  /// Lagatar kitne din (aaj se peeche) 70%+ tasks complete hue
  int _streak() {
    final today = DateUtil.dateOnly(DateTime.now());
    var streak = 0;
    for (var i = 0; i < 365; i++) {
      final d = today.subtract(Duration(days: i));
      final tasks = widget.store.forDate(d);
      final rate = tasks.isEmpty
          ? 0.0
          : tasks.where((t) => t.done).length / tasks.length;
      if (rate >= 0.7) {
        streak++;
      } else if (i == 0) {
        continue; // aaj abhi khatam nahi hua, isay skip karo
      } else {
        break;
      }
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtil.dateOnly(DateTime.now());
    final from = today.subtract(Duration(days: _days - 1));
    final tasks = widget.store.inRange(from, today);
    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final rate = total == 0 ? 0.0 : done / total;

    // Har din ka completion (bar chart ke liye) - week mein 7 bars
    final chartDays = List.generate(
        7, (i) => today.subtract(Duration(days: 6 - i)));
    final daily = chartDays.map((d) {
      final t = widget.store.forDate(d);
      return (
        date: d,
        total: t.length,
        done: t.where((x) => x.done).length,
      );
    }).toList();

    // Category wise breakdown
    final perCat = Category.values.map((c) {
      final t = tasks.where((x) => x.category == c).toList();
      return (cat: c, total: t.length, done: t.where((x) => x.done).length);
    }).where((e) => e.total > 0).toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    // Sab se acha din
    final best = daily.where((d) => d.total > 0).fold<({DateTime date, int total, int done})?>(
      null,
      (best, d) => best == null || d.done / d.total > best.done / best.total
          ? d
          : best,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Analytics',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text)),
                ),
                SegmentedButton<Period>(
                  segments: const [
                    ButtonSegment(value: Period.week, label: Text('7 Days')),
                    ButtonSegment(value: Period.month, label: Text('30 Days')),
                  ],
                  selected: {_period},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _period = s.first),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Overall rate ring ----
            _Card(
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CustomPaint(
                      painter: _RingPainter(rate),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${(rate * 100).round()}%',
                                style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.text)),
                            const Text('complete',
                                style: TextStyle(
                                    color: AppColors.subtext, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _period == Period.week
                              ? 'Pichle 7 din'
                              : 'Pichle 30 din',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        _legend(AppColors.primary, 'Completed', done),
                        const SizedBox(height: 6),
                        _legend(Colors.grey.shade300, 'Pending', total - done),
                        const SizedBox(height: 6),
                        _legend(Colors.transparent, 'Total', total),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Stat tiles ----
            Row(
              children: [
                _StatTile(
                  icon: Icons.local_fire_department,
                  color: const Color(0xFFF97316),
                  value: '${_streak()}',
                  label: 'Day Streak',
                ),
                const SizedBox(width: 12),
                _StatTile(
                  icon: Icons.emoji_events,
                  color: const Color(0xFFEAB308),
                  value: best == null ? '-' : DateUtil.days[best.date.weekday - 1],
                  label: 'Best Day',
                ),
                const SizedBox(width: 12),
                _StatTile(
                  icon: Icons.check_circle,
                  color: const Color(0xFF16A34A),
                  value: '$done',
                  label: 'Tasks Done',
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ---- Weekly bar chart ----
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Is Hafte ki Performance',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Har din kitne % tasks complete hue',
                      style: TextStyle(color: AppColors.subtext, fontSize: 13)),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 170,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: daily.map((d) {
                        final r = d.total == 0 ? 0.0 : d.done / d.total;
                        final isToday = DateUtil.sameDay(d.date, today);
                        return Expanded(
                          child: _Bar(
                            ratio: r,
                            label: DateUtil.days[d.date.weekday - 1],
                            caption: d.total == 0 ? '' : '${d.done}/${d.total}',
                            highlight: isToday,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Category breakdown ----
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category Breakdown',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 14),
                  if (perCat.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                          child: Text('Abhi koi data nahi',
                              style: TextStyle(color: AppColors.subtext))),
                    ),
                  ...perCat.map((e) {
                    final info = categoryInfo[e.cat]!;
                    final r = e.done / e.total;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: info.color.withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(info.icon, color: info.color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(info.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    const Spacer(),
                                    Text('${e.done}/${e.total}  ',
                                        style: const TextStyle(
                                            color: AppColors.subtext,
                                            fontSize: 12)),
                                    Text('${(r * 100).round()}%',
                                        style: TextStyle(
                                            color: info.color,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: r,
                                    minHeight: 8,
                                    backgroundColor: info.color.withAlpha(25),
                                    valueColor:
                                        AlwaysStoppedAnimation(info.color),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Insight ----
            _Card(
              color: AppColors.primary.withAlpha(20),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_insight(perCat, rate))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _insight(
      List<({Category cat, int total, int done})> perCat, double rate) {
    if (perCat.isEmpty) return 'Tasks add karein, phir yahan aap ki progress nazar aayegi.';
    final weakest = perCat.reduce(
        (a, b) => a.done / a.total <= b.done / b.total ? a : b);
    final name = categoryInfo[weakest.cat]!.name;
    if (rate >= 0.85) {
      return 'Zabardast! Aap ${(rate * 100).round()}% tasks complete kar rahe hain. Isi tarah jaari rakhein.';
    }
    return '$name mein aap sab se peeche hain. Is par thori zyada tawajjo dein.';
  }

  Widget _legend(Color c, String label, int value) => Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: AppColors.subtext)),
          const Spacer(),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      );
}

// ---------------- Small widgets ----------------

class _Card extends StatelessWidget {
  final Widget child;
  final Color? color;
  const _Card({required this.child, this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: color != null
              ? null
              : [
                  BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 12,
                      offset: const Offset(0, 4)),
                ],
        ),
        child: child,
      );
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(color: AppColors.subtext, fontSize: 12)),
            ],
          ),
        ),
      );
}

class _Bar extends StatelessWidget {
  final double ratio;
  final String label;
  final String caption;
  final bool highlight;
  const _Bar({
    required this.ratio,
    required this.label,
    required this.caption,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(caption,
              style: const TextStyle(fontSize: 10, color: AppColors.subtext)),
          const SizedBox(height: 4),
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) => Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => Container(
                      height: math.max(c.maxHeight * v, v > 0 ? 6 : 0),
                      decoration: BoxDecoration(
                        gradient: highlight
                            ? AppColors.gradient
                            : LinearGradient(colors: [
                                AppColors.primary.withAlpha(150),
                                AppColors.primaryLight.withAlpha(150),
                              ]),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
                  color: highlight ? AppColors.primary : AppColors.subtext)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);

    final bg = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, bg);

    final fg = Paint()
      ..shader = const SweepGradient(
        colors: [AppColors.primary, AppColors.primaryLight, AppColors.primary],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * value, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}
