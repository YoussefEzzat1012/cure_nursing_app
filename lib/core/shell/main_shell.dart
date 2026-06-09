import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/profile/presentation/pages/history_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../theme/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          DashboardPage(),
          HistoryPage(),
          SizedBox(), // placeholder for centre FAB
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, -4))
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
                    label: 'Home', selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
                _NavItem(icon: Icons.history_outlined, activeIcon: Icons.history_rounded,
                    label: 'History', selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
                // centre book button
                GestureDetector(
                  onTap: () => context.push('/booking'),
                  child: Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 28),
                  ),
                ),
                _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded,
                    label: 'Alerts', selected: _tab == 2, onTap: () => setState(() => _tab = 2)),
                _NavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded,
                    label: 'Profile', selected: _tab == 3, onTap: () => setState(() => _tab = 3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(selected ? activeIcon : icon,
              color: selected ? AppTheme.primary : Colors.grey[400], size: 24),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: selected ? AppTheme.primary : Colors.grey[400])),
        ],
      ),
    ),
  );
}
