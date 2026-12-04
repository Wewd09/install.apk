import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class NavTab {
  final IconData icon;
  final String label;
  final Widget screen;

  const NavTab({
    required this.icon,
    required this.label,
    required this.screen,
  });
}

/// Role dashboard shell: AppBar with logout + bottom navigation between
/// the role's main sections, matching the Figma bottom-nav designs.
class AppShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<NavTab> tabs;

  const AppShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tabs,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  Future<void> _logout() async {
    await AuthService.signOut();
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: Theme.of(context).textTheme.titleMedium),
            Text(widget.subtitle,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _logout,
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [for (final t in widget.tabs) t.screen],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in widget.tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}
