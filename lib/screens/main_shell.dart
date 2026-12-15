import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/task_store.dart';
import '../utils/constants.dart';
import 'analytics_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Login ke baad wali main screen: neeche Bottom Navigation
class MainShell extends StatefulWidget {
  final AppUser user;
  const MainShell({super.key, required this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final TaskStore _store = TaskStore(widget.user.email)..load();
  int _index = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        if (_store.loading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final pages = [
          HomeScreen(user: widget.user, store: _store),
          AnalyticsScreen(store: _store),
          ProfileScreen(user: widget.user, store: _store),
        ];
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primary.withAlpha(35),
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.primary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart, color: AppColors.primary),
                label: 'Analytics',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: AppColors.primary),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
