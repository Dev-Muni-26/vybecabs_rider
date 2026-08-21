import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vybecabs_rider/main.dart';

class VybeCabsApp extends StatelessWidget {
  const VybeCabsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(
            authRepository: AuthRepository(),
          )..add(const AuthCheckRequested()),
        ),
        BlocProvider<RideBloc>(
          create: (_) => RideBloc(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.buildRouter(
            context.read<AuthBloc>(),
          );

          return MaterialApp.router(
            title: 'VybeCabs',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: router,
          );
        },
      ),
    );
  }
}