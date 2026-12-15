import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF5B5FEF);
  static const primaryLight = Color(0xFF8E7CF8);
  static const bg = Color(0xFFF4F5FB);
  static const text = Color(0xFF1F2340);
  static const subtext = Color(0xFF7A7F9A);

  static const gradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

enum Category { namaz, gym, study, grocery, work, personal }

class CategoryInfo {
  final String name;
  final IconData icon;
  final Color color;
  const CategoryInfo(this.name, this.icon, this.color);
}

const Map<Category, CategoryInfo> categoryInfo = {
  Category.namaz: CategoryInfo('Namaz', Icons.mosque, Color(0xFF16A34A)),
  Category.gym: CategoryInfo('Gym', Icons.fitness_center, Color(0xFFEF4444)),
  Category.study: CategoryInfo('Study', Icons.menu_book, Color(0xFF3B82F6)),
  Category.grocery: CategoryInfo('Grocery', Icons.shopping_cart, Color(0xFFF59E0B)),
  Category.work: CategoryInfo('Work', Icons.work, Color(0xFF8B5CF6)),
  Category.personal: CategoryInfo('Personal', Icons.person, Color(0xFFEC4899)),
};

class DateUtil {
  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const fullDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  /// Date ko sirf din tak rakhta hai (time hata deta hai)
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String pretty(DateTime d) =>
      '${fullDays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';

  static String short(DateTime d) => '${d.day} ${months[d.month - 1]}';

  static String label(DateTime d) {
    final today = dateOnly(DateTime.now());
    final diff = dateOnly(d).difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == -1) return 'Yesterday';
    if (diff == 1) return 'Tomorrow';
    return short(d);
  }
}
