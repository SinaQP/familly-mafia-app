import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/game/presentation/screens/deal_screen.dart';
import '../../features/game/presentation/screens/home_screen.dart';
import '../../features/game/presentation/screens/info_screen.dart';
import '../../features/game/presentation/screens/last_move_card_screen.dart';
import '../../features/game/presentation/screens/list_screen.dart';
import '../../features/game/presentation/screens/player_info_screen.dart';
import '../../features/game/presentation/screens/setup_screen.dart';
import '../../features/game/presentation/screens/timer_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/info',
        builder: (context, state) => const InfoScreen(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const SetupScreen(),
      ),
      GoRoute(
        path: '/deal',
        builder: (context, state) => const DealScreen(),
      ),
      GoRoute(
        path: '/list',
        builder: (context, state) => const ListScreen(),
      ),
      GoRoute(
        path: '/player-info',
        builder: (context, state) => const PlayerInfoScreen(),
      ),
      GoRoute(
        path: '/last-move-card',
        builder: (context, state) => const LastMoveCardScreen(),
      ),
      GoRoute(
        path: '/timer',
        builder: (context, state) => const TimerScreen(),
      ),
    ],
  );
});
