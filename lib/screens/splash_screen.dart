import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 📚 BlocListener — runs the callback on state changes but builds no UI from state.
    // Navigation is a SIDE EFFECT (one-shot action), not a widget to render.
    // If this were inside BlocBuilder, Navigator.push would fire every rebuild.
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // 📚 pushNamedAndRemoveUntil removes every route below, so the user
          // cannot press Back to return to SplashScreen after logging in.
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/topics', (_) => false);
        } else if (state is AuthUnauthenticated) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (_) => false);
        }
        // AuthInitial and AuthLoading: stay on splash, keep showing spinner.
      },
      child: const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
