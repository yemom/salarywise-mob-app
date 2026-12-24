
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_theme.dart';
import '../../core/providers/analysis_providers.dart';

/// Bottom navigation shell persisting across the five main destinations,
/// matching the Stitch 5-tab bar with a centered circular AI action button.
class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const destinations = [
    (route: AppRoute.home, icon: Icons.home_outlined, selected: Icons.home_rounded, label: 'Home'),
    (route: AppRoute.transactions, icon: Icons.receipt_long_outlined, selected: Icons.receipt_long_rounded, label: 'Activity'),
    (route: AppRoute.aiAssistant, icon: Icons.auto_awesome_outlined, selected: Icons.auto_awesome, label: 'AI'),
    (route: AppRoute.savings, icon: Icons.savings_outlined, selected: Icons.savings_rounded, label: 'Savings'),
    (route: AppRoute.profile, icon: Icons.person_outline_rounded, selected: Icons.person_rounded, label: 'Profile'),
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
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isLight ? Colors.white : AppColors.darkSurface,
          border: Border(
            top: BorderSide(
              color: isLight ? AppColors.stitchBorder : const Color(0xFF1E293B),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                for (var i = 0; i < MainShell.destinations.length; i++)
                  if (i == 2)
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go(MainShell.destinations[i].route),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.stitchBlue,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.stitchBlue.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'AI',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: index == 2 ? FontWeight.w700 : FontWeight.w600,
                                color: index == 2
                                    ? AppColors.stitchBlue
                                    : AppColors.stitchMutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go(MainShell.destinations[i].route),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              index == i
                                  ? MainShell.destinations[i].selected
                                  : MainShell.destinations[i].icon,
                              size: 22,
                              color: index == i
                                  ? (isLight ? AppColors.stitchBlue : AppColors.darkSecondary)
                                  : AppColors.stitchMutedText,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              MainShell.destinations[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: index == i ? FontWeight.w700 : FontWeight.w500,
                                color: index == i
                                    ? (isLight ? AppColors.stitchBlue : AppColors.darkSecondary)
                                    : AppColors.stitchMutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
