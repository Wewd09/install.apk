import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../widgets/app_shell.dart';
import 'customer_home_tab.dart';
import 'customer_orders_tab.dart';
import 'customer_payments_tab.dart';
import 'messages_screen.dart';

/// Shop Customer shell: Dashboard / My orders / Payments / Messages.
class CustomerDashboard extends StatelessWidget {
  final AppUser user;

  const CustomerDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Needlefull / Shop Customer',
      subtitle: 'Customer',
      tabs: [
        NavTab(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            screen: CustomerHomeTab(user: user)),
        const NavTab(
            icon: Icons.checkroom_outlined,
            label: 'My orders',
            screen: CustomerOrdersTab()),
        const NavTab(
            icon: Icons.payments_outlined,
            label: 'Payments',
            screen: CustomerPaymentsTab()),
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
