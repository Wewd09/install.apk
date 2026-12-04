import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../widgets/app_shell.dart';
import 'admin_home_tab.dart';
import 'admin_team_tab.dart';
import 'admin_transactions_tab.dart';
import 'messages_screen.dart';

/// Shop Manager shell: Dashboard / Transactions / Team / Messages.
class AdminDashboard extends StatelessWidget {
  final AppUser user;

  const AdminDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Needlefull / Shop Manager',
      subtitle: 'Manager',
      tabs: [
        NavTab(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            screen: AdminHomeTab(user: user)),
        const NavTab(
            icon: Icons.receipt_long_outlined,
            label: 'Transactions',
            screen: AdminTransactionsTab()),
        const NavTab(
            icon: Icons.groups_outlined,
            label: 'Team',
            screen: AdminTeamTab()),
        const NavTab(
            icon: Icons.chat_bubble_outline,
            label: 'Messages',
            screen: MessagesScreen(
                heading: 'Messages',
                subtitle: 'A little closer to every customer.')),
      ],
    );
  }
}
