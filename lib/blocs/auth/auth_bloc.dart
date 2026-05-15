import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import 'auth_event.dart';
import 'auth_state.dart';

// 📚 Bloc<Event, State> is the flutter_bloc base class.
// It exposes a Stream<State> that BlocBuilder listens to,
// and an add(Event) method that the UI calls.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ForumRepository _repository;

  // 📚 StreamSubscription holds a handle to an active stream listener.
  // We store it so we can cancel it in close() — without this handle,
  // we have no way to unsubscribe and the listener leaks.
  StreamSubscription<AuthUser?>? _authSubscription;

  // 📚 Constructor takes ForumRepository (the ABSTRACT type), not FirebaseForumRepository.
  // In production: AuthBloc(repository: FirebaseForumRepository())
  // In tests:      AuthBloc(repository: MockForumRepository())
  // The BLoC code is identical in both cases — this is dependency injection.
  AuthBloc({required ForumRepository repository})
      : _repository = repository,
        super(const AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthUserChanged>(_onAuthUserChanged);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  // ── Handlers ──────────────────────────────────────────────────────────────

  void _onAuthStarted(AuthStarted event, Emitter<AuthState> emit) {
    _authSubscription?.cancel(); // defensive: cancel any previous subscription
    // 📚 .listen() opens the stream and runs the callback for every emission.
    // We don't call emit() here — that's illegal from a plain callback.
    // Instead we dispatch AuthUserChanged, which has its own handler that emits.
    _authSubscription = _repository.authStateChanges.listen(
      (user) => add(AuthUserChanged(user)),
      // If the stream itself errors (e.g. Firebase connectivity), go to Unauthenticated.
      onError: (_) => add(const AuthUserChanged(null)),
    );
    // _onAuthStarted returns immediately. The subscription runs in the background.
  }

  void _onAuthUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    // 📚 This is the only place AuthAuthenticated and AuthUnauthenticated are emitted.
    // Sign-in, sign-up, and app restart all converge here via the same stream.
    if (event.user != null) {
      emit(AuthAuthenticated(user: event.user!));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.signUp(event.email, event.password, event.displayName);
      // 📚 No emit(AuthAuthenticated) here. signUp succeeds → Firebase Auth updates
      // → authStateChanges fires → _onAuthUserChanged emits AuthAuthenticated.
      // This keeps the "user is now logged in" logic in ONE place.
    } catch (e) {
      emit(AuthFailure(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.signIn(event.email, event.password);
      // Same as signUp: AuthAuthenticated arrives via the stream, not here.
    } catch (e) {
      emit(AuthFailure(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.signOut();
    // signOut causes authStateChanges to emit null → AuthUnauthenticated via stream.
  }

  // 📚 close() is called when the BLoC is removed from the widget tree.
  // ALWAYS cancel stream subscriptions here. The subscription holds a reference
  // to this BLoC's add() method. Without cancel(), the BLoC can never be GC'd
  // even after the widget that created it is destroyed — a memory leak.
  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
