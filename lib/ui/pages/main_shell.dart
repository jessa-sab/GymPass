import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'classes_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'scan_page.dart';

/// One tab in the bottom navigation bar.
class _Tab {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function() page;
  const _Tab(this.label, this.icon, this.selectedIcon, this.page);
}

/// Bottom navigation. Each role sees its own tabs:
/// members: Home, Classes, History
/// staff:   Scan, Classes, History
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static final _memberTabs = [
    _Tab('Home', Icons.badge_outlined, Icons.badge, () => const HomePage()),
    _Tab('Classes', Icons.event_outlined, Icons.event, () => const ClassesPage()),
    _Tab('History', Icons.history, Icons.history, () => const HistoryPage()),
  ];

  static final _staffTabs = [
    _Tab('Scan', Icons.qr_code_scanner, Icons.qr_code_scanner, () => const ScanPage()),
    _Tab('Classes', Icons.event_outlined, Icons.event, () => const ClassesPage()),
    _Tab('History', Icons.history, Icons.history, () => const HistoryPage()),
  ];

  @override
  Widget build(BuildContext context) {
    final isStaff = context.select<AuthProvider, bool>((a) => a.user?.isStaff ?? false);
    final tabs = isStaff ? _staffTabs : _memberTabs;
    final index = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      // Only the selected tab is built, so the camera runs only on Scan.
      body: KeyedSubtree(
        key: ValueKey('${isStaff}_$index'),
        child: tabs[index].page(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
