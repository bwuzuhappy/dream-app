import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_page.dart';
import '../../features/discover/discover_page.dart';
import '../../features/journey/journey_page.dart';
import '../../features/projects/projects_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/dream_engine/pages/dream_engine_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/dream-engine',
        builder: (_, __) => const DreamEnginePage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomePage(),
          ),
          GoRoute(
            path: '/discover',
            builder: (_, __) => const DiscoverPage(),
          ),
          GoRoute(
            path: '/journey',
            builder: (_, __) => const JourneyPage(),
          ),
          GoRoute(
            path: '/projects',
            builder: (_, __) => const ProjectsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfilePage(),
          ),
        ],
      ),
    ],
  );
}

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({
    super.key,
    required this.child,
  });

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    if (location.startsWith('/discover')) return 1;
    if (location.startsWith('/journey')) return 2;
    if (location.startsWith('/projects')) return 3;
    if (location.startsWith('/profile')) return 4;

    return 0;
  }

  void _navigate(BuildContext context, int index) {
    const routes = [
      '/home',
      '/discover',
      '/journey',
      '/projects',
      '/profile',
    ];

    context.go(routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex(context),
        onDestinationSelected: (index) {
          _navigate(context, index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Journey',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
