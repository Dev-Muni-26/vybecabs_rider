import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vybecabs_rider/main.dart';


class AppRouter {
  const AppRouter._();

  static const splashScreen = '/';
  static const loginScreen = '/login-screen';
  static const signupScreen = '/signup-screen';
  static const homeScreen = '/home-screen';

  static const findingDriverScreen = '/finding-driver';
  static const trackingScreen = '/tracking';
  static const tripCompletedScreen = '/trip-completed';
  static const historyScreen = '/history';

  static GoRouter buildRouter(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: GlobalContext.navigatorKey,
      initialLocation: splashScreen,

      refreshListenable: _AuthBlocRefreshStream(
        authBloc.stream,
      ),

      redirect: (context, state) {
        final status = authBloc.state.status;

        final location = state.matchedLocation;

        final isSplash = location == splashScreen;
        final isLogin = location == loginScreen;

        if (status == AuthStatus.unknown) {
          return isSplash ? null : splashScreen;
        }

        if (status == AuthStatus.unauthenticated) {
          return isLogin ? null : loginScreen;
        }

        if (status == AuthStatus.authenticated) {
          if (isSplash || isLogin) {
            return homeScreen;
          }

          return null;
        }

        return null;
      },

      routes: [
        GoRoute(
          path: splashScreen,
          name: splashScreen,
          builder: (context, state) {
            return const SplashScreen();
          },
        ),

        GoRoute(
          path: loginScreen,
          name: loginScreen,
          builder: (context, state) {
            return const LoginScreen();
          },
        ),

        GoRoute(
          path: homeScreen,
          name: homeScreen,
          builder: (context, state) {
            return const HomeScreen();
          },
        ),

        GoRoute(
          path: findingDriverScreen,
          name: findingDriverScreen,
          builder: (context, state) {
            return const FindingDriverScreen();
          },
        ),

        GoRoute(
          path: trackingScreen,
          name: trackingScreen,
          builder: (context, state) {
            return const LiveTrackingScreen();
          },
        ),

        GoRoute(
          path: tripCompletedScreen,
          name: tripCompletedScreen,
          builder: (context, state) {
            return const TripCompletedScreen();
          },
        ),

        GoRoute(
          path: historyScreen,
          name: historyScreen,
        builder: (context, state) {
            return const RideHistoryScreen();
          },
        ),
      ],
    );
  }
}

class _AuthBlocRefreshStream extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  _AuthBlocRefreshStream(Stream<AuthState> stream) {
    _subscription = stream.listen(
      (_) {
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}