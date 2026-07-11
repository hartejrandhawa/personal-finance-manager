import 'package:flutter/material.dart';
import 'dashboard.dart';
import 'accounts.dart';
import 'settings.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // The screens that correspond to the navigation bar items
  final List<Widget> _pages = <Widget>[
    const DashboardPage(username: 'User'),
    const AccountsPage(), // Use the actual page
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // The body switches based on the selected index
      body: _pages[_selectedIndex],

      bottomNavigationBar: NavigationBar(
        height: 80,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: <Widget>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Image.asset(
              'assets/icons/accounts.png',
              width: 24,
              height: 24,
              color: colorScheme.onSurfaceVariant,
            ),
            selectedIcon: Image.asset(
              'assets/icons/accounts.png',
              width: 24,
              height: 24,
              color: colorScheme.primary,
            ),
            label: 'Accounts',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
