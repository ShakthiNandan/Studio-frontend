import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'ui/screens/home/home_screen.dart';
import 'ui/screens/studio/studio_control_screen.dart';
import 'ui/screens/terminal/terminal_screen.dart';

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/studio/:name',
      builder: (context, state) {
        final name = state.pathParameters['name']!;
        return StudioControlScreen(studioName: name);
      },
    ),
    GoRoute(
      path: '/terminal',
      builder: (context, state) => const TerminalScreen(),
    ),
  ],
);

class StudioControlApp extends StatelessWidget {
  const StudioControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudioControl',
      theme: darkTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
