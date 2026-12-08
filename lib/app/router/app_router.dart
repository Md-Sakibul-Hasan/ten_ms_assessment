import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notices/presentation/screens/notice_board_screen.dart';

/// Single source of truth for navigation. Feature routes will be added here
/// as the notices feature is built out.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const NoticeBoardScreen(),
      ),
    ],
  );
});
