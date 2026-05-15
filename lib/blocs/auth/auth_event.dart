import 'package:equatable/equatable.dart';
import 'package:forum_repository/forum_repository.dart';

// 📚 Equatable overrides == and hashCode based on props.
// BlocBuilder uses == to decide whether to rebuild. Without Equatable,
// two AuthSignInRequested('a','b') objects would be != (different instances),
// potentially causing duplicate rebuilds or missed optimisations.
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

// Dispatched once by the App widget on startup.
// Kicks off the authStateChanges subscription so the BLoC reacts
// to sign-in, sign-out, and session restoration automatically.
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

// 📚 INTERNAL — only AuthBloc dispatches this, never UI code.
// Lives here so auth_bloc.dart can import and register a handler for it.
// We can't call emit() from inside a stream .listen() callback — so instead
// the listener dispatches this event, and its handler safely calls emit().
class AuthUserChanged extends AuthEvent {
  final AuthUser? user;
  const AuthUserChanged(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  const AuthSignUpRequested({
    required this.email,
    required this.password,
    required this.displayName,
  });
  @override
  List<Object?> get props => [email, password, displayName];
}

class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthSignInRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
