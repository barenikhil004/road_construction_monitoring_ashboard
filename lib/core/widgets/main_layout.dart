import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../extensions/responsive_ext.dart';
import '../providers/core_providers.dart';
import '../constants/app_colors.dart';
import '../../features/notifications/providers/notifications_provider.dart';

class MainLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainLayout({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final themeMode = themeProvider.themeMode;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    // Watch unread notifications count
    final unreadCount = context.watch<NotificationsProvider>().unreadCount;

    final tabs = [
      _NavigationDestinationData(
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
        label: 'Dashboard',
      ),
      _NavigationDestinationData(
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment,
        label: 'Projects',
      ),
      _NavigationDestinationData(
        icon: Icons.compare_outlined,
        selectedIcon: Icons.compare,
        label: 'Compare',
      ),
      _NavigationDestinationData(
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
        label: 'Analytics',
      ),
      _NavigationDestinationData(
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications,
        label: 'Alerts',
        badgeCount: unreadCount,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.engineering,
                color: AppColors.accentAmber,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'GovRoad Monitor',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme(!isDark);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (!context.isMobile)
            _buildNavigationRail(context, tabs, themeMode),
          
          Expanded(
            child: ClipRect(
              child: navigationShell,
            ),
          ),
        ],
      ),
      bottomNavigationBar: context.isMobile
          ? _buildBottomNavigationBar(context, tabs)
          : null,
    );
  }

  Widget _buildNavigationRail(
    BuildContext context,
    List<_NavigationDestinationData> tabs,
    ThemeMode currentTheme,
  ) {
    return NavigationRail(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (int index) {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      labelType: NavigationRailLabelType.all,
      backgroundColor: Theme.of(context).colorScheme.surface,
      indicatorColor: AppColors.accentAmber.withOpacity(0.15),
      selectedIconTheme: const IconThemeData(color: AppColors.accentAmber),
      unselectedIconTheme: IconThemeData(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextMuted
            : AppColors.lightTextMuted,
      ),
      selectedLabelTextStyle: const TextStyle(
        color: AppColors.accentAmber,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextMuted
            : AppColors.lightTextMuted,
        fontSize: 12,
      ),
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: PopupMenuButton<ThemeMode>(
              icon: const Icon(Icons.settings_suggest_outlined),
              tooltip: 'Theme settings',
              onSelected: (mode) {
                context.read<ThemeProvider>().setThemeMode(mode);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: ThemeMode.light,
                  child: Row(
                    children: [
                      Icon(Icons.light_mode, size: 18),
                      SizedBox(width: 8),
                      Text('Light Mode'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: ThemeMode.dark,
                  child: Row(
                    children: [
                      Icon(Icons.dark_mode, size: 18),
                      SizedBox(width: 8),
                      Text('Dark Mode'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: ThemeMode.system,
                  child: Row(
                    children: [
                      Icon(Icons.settings, size: 18),
                      SizedBox(width: 8),
                      Text('System Mode'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      destinations: tabs.map((tab) {
        return NavigationRailDestination(
          icon: _buildBadgeIcon(tab.icon, tab.badgeCount),
          selectedIcon: _buildBadgeIcon(tab.selectedIcon, tab.badgeCount),
          label: Text(tab.label),
        );
      }).toList(),
    );
  }

  Widget _buildBottomNavigationBar(
    BuildContext context,
    List<_NavigationDestinationData> tabs,
  ) {
    return NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (int index) {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      backgroundColor: Theme.of(context).colorScheme.surface,
      indicatorColor: AppColors.accentAmber.withOpacity(0.15),
      destinations: tabs.map((tab) {
        return NavigationDestination(
          icon: _buildBadgeIcon(tab.icon, tab.badgeCount),
          selectedIcon: _buildBadgeIcon(tab.selectedIcon, tab.badgeCount),
          label: tab.label,
        );
      }).toList(),
    );
  }

  Widget _buildBadgeIcon(IconData iconData, int? badgeCount) {
    if (badgeCount == null || badgeCount == 0) {
      return Icon(iconData);
    }
    return Badge(
      label: Text(badgeCount.toString()),
      child: Icon(iconData),
    );
  }
}

class _NavigationDestinationData {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int? badgeCount;

  _NavigationDestinationData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount,
  });
}
