import 'package:material_ui/material_ui.dart';

import '../../features/dashboard/dashboard_screen.dart';
import '../../features/health/health_screen.dart';
import '../../features/medication/schedule_screen.dart';
import '../../features/statistics/statistics_screen.dart';
import '../../features/profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    DashboardScreen(),
    HealthScreen(),
    ScheduleScreen(),
    StatisticsScreen(),
    ProfileScreen(),
  ];

  static const List<String> _labels = [
    'Beranda',
    'Kesehatan',
    'Jadwal',
    'Statistik',
    'Profil',
  ];

  static const List<IconData> _icons = [
    Icons.home_outlined,
    Icons.favorite_border_rounded,
    Icons.calendar_today_outlined,
    Icons.bar_chart_outlined,
    Icons.person_outline_rounded,
  ];

  static const List<IconData> _selectedIcons = [
    Icons.home_rounded,
    Icons.favorite_rounded,
    Icons.calendar_today_rounded,
    Icons.bar_chart_rounded,
    Icons.person_rounded,
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isTablet = width >= 600;
        final isExpanded = width >= 1024;

        return Scaffold(
          body: Row(
            children: [
              if (isTablet) ...[
                SafeArea(
                  child: NavigationRail(
                    extended: isExpanded,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _onDestinationSelected,
                    labelType: isExpanded
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    destinations: List.generate(
                      _labels.length,
                      (index) => NavigationRailDestination(
                        icon: Icon(_icons[index]),
                        selectedIcon: Icon(_selectedIcons[index]),
                        label: Text(_labels[index]),
                      ),
                    ),
                  ),
                ),

                const VerticalDivider(width: 1, thickness: 1),
              ],

              Expanded(
                child: SafeArea(
                  bottom: isTablet,
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _screens,
                  ),
                ),
              ),
            ],
          ),

          bottomNavigationBar: isTablet
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onDestinationSelected,
                  destinations: List.generate(
                    _labels.length,
                    (index) => NavigationDestination(
                      icon: Icon(_icons[index]),
                      selectedIcon: Icon(_selectedIcons[index]),
                      label: _labels[index],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
