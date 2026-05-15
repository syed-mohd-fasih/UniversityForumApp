import 'package:equatable/equatable.dart';
import 'package:forum_repository/forum_repository.dart';

abstract class TopicsState extends Equatable {
  const TopicsState();
  @override
  List<Object?> get props => [];
}

// Before the Firestore subscription has emitted its first snapshot.
class TopicsInitial extends TopicsState {
  const TopicsInitial();
}

// Shown while the first snapshot is on its way (brief — Firestore is fast).
class TopicsLoading extends TopicsState {
  const TopicsLoading();
}

// 📚 Carries the full list of topics from the latest Firestore snapshot.
// Every time Firestore emits, a NEW TopicsLoaded instance is emitted.
// BlocBuilder compares states using Equatable — if the list is identical,
// no rebuild occurs (performance optimisation).
class TopicsLoaded extends TopicsState {
  final List<Topic> topics;
  const TopicsLoaded({required this.topics});
  @override
  List<Object?> get props => [topics];
}

class TopicsFailure extends TopicsState {
  final String message;
  const TopicsFailure({required this.message});
  @override
  List<Object?> get props => [message];
}
