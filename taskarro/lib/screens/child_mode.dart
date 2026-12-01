import 'package:flutter/material.dart';

import 'child_progress.dart';
import '../models/child.dart';
import 'child_tasks.dart';
import 'child_challenges.dart';
import 'child_badges.dart';
import 'child_profile.dart';

class ChildModeScreen extends StatefulWidget {
  const ChildModeScreen({super.key, required this.child});

  final Child child;

  @override
  State<ChildModeScreen> createState() => _ChildModeScreenState();
}

class _ChildModeScreenState extends State<ChildModeScreen> {
  int selectedIndex = 0;

  // Kept here so a new character chosen in Profile shows on every tab
  late Child _child;

  @override
  void initState() {
    super.initState();
    _child = widget.child;
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      ChildTasksScreen(child: _child),
      ChildProgressScreen(child: _child),
      ChildChallengesScreen(child: _child),
      ChildBadgesScreen(child: _child),
      ChildProfileScreen(
        child: _child,
        onChildUpdated: (updatedChild) {
          setState(() => _child = updatedChild);
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taskarro Child'),
        backgroundColor: Colors.transparent,
      ),
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_fire_department_outlined),
            selectedIcon: Icon(Icons.local_fire_department),
            label: 'Challenges',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Badges',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
