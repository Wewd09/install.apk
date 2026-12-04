import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../widgets/app_shell.dart';
import 'employee_home_tab.dart';
import 'employee_orders_tab.dart';
import 'employee_schedule_tab.dart';
import 'messages_screen.dart';

/// Shop Staff shell: Dashboard / My orders / Schedule / Messages.
class EmployeeDashboard extends StatelessWidget {
  final AppUser user;

  const EmployeeDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Needlefull / Shop Staff',
      subtitle: 'Staff',
      tabs: [
        NavTab(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            screen: EmployeeHomeTab(user: user)),
        const NavTab(
            icon: Icons.checkroom_outlined,
            label: 'My orders',
            screen: EmployeeOrdersTab()),
        const NavTab(
            icon: Icons.calendar_month_outlined,
            label: 'Schedule',
            screen: EmployeeScheduleTab()),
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
