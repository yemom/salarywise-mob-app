
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../core/providers/analysis_providers.dart';

/// Bottom navigation shell persisting across the five main destinations.
///
/// Opening the shell triggers the rolling 10-day financial analysis check
/// (skipped when the last analysis is less than 10 days old).
class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const destinations = [
    (route: AppRoute.home, icon: Icons.home_outlined, selected: Icons.home, label: 'Home'),
    (route: AppRoute.transactions, icon: Icons.receipt_long_outlined, selected: Icons.receipt_long, label: 'Transactions'),
    (route: AppRoute.aiAssistant, icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome, label: 'AI'),
    (route: AppRoute.savings, icon: Icons.savings_outlined, selected: Icons.savings, label: 'Savings'),
    (route: AppRoute.profile, icon: Icons.person_outline, selected: Icons.person, label: 'Profile'),
  ];

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Runs only when 10 days have elapsed - safe to call on every open.
      ref.read(analysisRunnerProvider).run();
    });
  }

  int _indexForLocation(String location) {
    for (var i = 0; i < MainShell.destinations.length; i++) {
      if (location == MainShell.destinations[i].route) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _indexForLocation(location);
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          context.go(MainShell.destinations[value].route);
        },
        destinations: [
          for (final destination in MainShell.destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selected),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
