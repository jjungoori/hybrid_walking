import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/bus/presentation/providers/selected_bus_provider.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/bus/presentation/pages/bus_selection_page.dart';
import '../../features/bus/presentation/pages/scan_page.dart';
import '../../features/home/presentation/home.dart';
import '../../features/home/presentation/pages/all_features_page.dart';
import '../../features/note/presentation/pages/note_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/students/presentation/pages/student_add_page.dart';
import '../../features/students/presentation/pages/student_list_page.dart';

final goRouterProvider = Provider((ref) {
  final authState = ref.watch(authStateProvider);
  final authStream = ref.watch(authStateProvider.stream);
  String? redirectGuard(GoRouterState state) {
    final location = state.fullPath ?? '';
    final selectedBusId = ref.read(selectedBusIdProvider);
    // ignore: avoid_print
    print('[Router] location=$location authLoading=${authState.isLoading} user=${authState.value?.id} busId=$selectedBusId');

    if (authState.isLoading) {
      return null;
    }

    final isLoggedIn = authState.value != null;

    if (!isLoggedIn && location != '/login' && location != '/splash') {
      // ignore: avoid_print
      print('[Router] redirect -> /login (not logged in)');
      return '/login';
    }

    if (isLoggedIn && (location == '/login' || location == '/splash')) {
      // ignore: avoid_print
      print('[Router] redirect -> /busSelection (logged in)');
      return '/busSelection';
    }

    final requiresBus = location == '/studentList' || location == '/note';
    if (requiresBus && selectedBusId == null) {
      // ignore: avoid_print
      print('[Router] redirect -> /busSelection (missing busId)');
      return '/busSelection';
    }

    return null;
  }

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authStream),
    redirect: (context, state) => redirectGuard(state),
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/busSelection',
        builder: (context, state) => const BusSelectionPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/allFeatures',
        builder: (context, state) => const AllFeaturesPage(),
      ),
      GoRoute(
        path: '/studentList',
        builder: (context, state) => const StudentListPage(),
      ),
      GoRoute(
        path: '/studentAdd',
        builder: (context, state) => const StudentAddPage(),
      ),
      GoRoute(
        path: '/note',
        builder: (context, state) => const NotePage(),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ScanPage(),
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
