import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import '../widgets/error_snackbar.dart';
import '../widgets/loading_overlay.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 📚 BlocConsumer = BlocListener + BlocBuilder in one widget.
    // listener: handles side-effects (SnackBar on failure).
    // builder: rebuilds UI when state changes (show/hide loading overlay).
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          showErrorSnackBar(context, state.message);
        } else if (state is AuthAuthenticated) {
          // 📚 SplashScreen was removed from the stack when it pushed /login, so
          // its BlocListener is dead. We listen here instead to handle the redirect
          // after a successful login.
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/topics', (_) => false);
        }
      },
      builder: (context, state) {
        return LoadingOverlay(
          isLoading: state is AuthLoading,
          child: Scaffold(
            appBar: AppBar(title: const Text('Sign In')),
            body: const Padding(
              padding: EdgeInsets.all(24),
              child: _LoginForm(),
            ),
          ),
        );
      },
    );
  }
}

// 📚 StatefulWidget for the form — manages text controllers and FormState only.
// This is LOCAL UI state (not business logic), so StatefulWidget is appropriate here.
// The BLoC owns the auth result; this widget only owns the raw text inputs.
class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    // 📚 context.read<AuthBloc>() reads the BLoC without subscribing to state changes.
    // We only need to dispatch an event here — no rebuild needed.
    context.read<AuthBloc>().add(AuthSignInRequested(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<AuthBloc>().state is AuthLoading;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          Text('University Forums',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 40),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email_outlined),
            ),
            // 📚 validator runs when _formKey.currentState!.validate() is called.
            // Return a non-null string to show an inline error; return null to pass.
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.lock_outlined),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 6) return 'Minimum 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            // 📚 Disable button while loading to prevent duplicate submissions.
            onPressed: isLoading ? null : () => _submit(context),
            child: const Text('Sign In'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/signup'),
            child: const Text("Don't have an account? Sign up"),
          ),
        ],
      ),
    );
  }
}
