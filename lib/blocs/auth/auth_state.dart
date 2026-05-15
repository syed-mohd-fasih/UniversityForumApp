import 'package:equatable/equatable.dart';
import 'package:forum_repository/forum_repository.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

// 📚 The starting state before authStateChanges has emitted anything.
// SplashScreen shows while in this state — no flash of wrong content.
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Shown during signIn / signUp network calls — drives the LoadingOverlay.
class AuthLoading extends AuthState {
  const AuthLoading();
}

// 📚 Carries the AuthUser model, NOT Firebase's own User type.
// The BLoC layer only knows about our own models. The UI can safely
// read user.displayName without importing firebase_auth.
class AuthAuthenticated extends AuthState {
  final AuthUser user;
  const AuthAuthenticated({required this.user});
  @override
  List<Object?> get props => [user];
}

// Emitted when authStateChanges fires with null (no logged-in user).
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

// 📚 Carries the error message from the caught Exception.
// The UI reads state.message and shows it in a SnackBar — no try/catch in widgets.
class AuthFailure extends AuthState {
  final String message;
  const AuthFailure({required this.message});
  @override
  List<Object?> get props => [message];
}
