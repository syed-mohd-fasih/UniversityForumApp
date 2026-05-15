import 'package:equatable/equatable.dart';

abstract class TopicsEvent extends Equatable {
  const TopicsEvent();
  @override
  List<Object?> get props => [];
}

// Dispatched by TopicsScreen on first build — starts the Firestore subscription.
class TopicsSubscriptionRequested extends TopicsEvent {
  const TopicsSubscriptionRequested();
}

// 📚 INTERNAL — dispatched by the StreamSubscription listener, never by UI.
// Carries the fresh list of topics that just arrived from Firestore.
class TopicsUpdated extends TopicsEvent {
  final List topics;
  const TopicsUpdated(this.topics);
  @override
  List<Object?> get props => [topics];
}

// Dispatched by the "New Topic" bottom sheet when the user submits.
// 📚 authorName and authorUid come from AuthBloc.state — the UI reads them
// before dispatching this event so the BLoC doesn't need to know about AuthBloc.
class TopicCreated extends TopicsEvent {
  final String title;
  final String authorName;
  final String authorUid;
  const TopicCreated({
    required this.title,
    required this.authorName,
    required this.authorUid,
  });
  @override
  List<Object?> get props => [title, authorName, authorUid];
}
