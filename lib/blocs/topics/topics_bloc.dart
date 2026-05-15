import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import 'topics_event.dart';
import 'topics_state.dart';

class TopicsBloc extends Bloc<TopicsEvent, TopicsState> {
  final ForumRepository _repository;
  StreamSubscription<List<Topic>>? _topicsSubscription;

  TopicsBloc({required ForumRepository repository})
      : _repository = repository,
        super(const TopicsInitial()) {
    on<TopicsSubscriptionRequested>(_onSubscriptionRequested);
    on<TopicsUpdated>(_onTopicsUpdated);
    on<TopicCreated>(_onTopicCreated);
  }

  void _onSubscriptionRequested(
    TopicsSubscriptionRequested event,
    Emitter<TopicsState> emit,
  ) {
    emit(const TopicsLoading());
    _topicsSubscription?.cancel();
    // 📚 _repository.getTopics() returns Stream<List<Topic>>.
    // .listen() fires the callback for every Firestore snapshot.
    // We dispatch TopicsUpdated instead of calling emit() directly —
    // emit() is not safe to call from a plain stream callback.
    _topicsSubscription = _repository.getTopics().listen(
      (topics) => add(TopicsUpdated(topics)),
      onError: (e) => add(const TopicsUpdated([])),
    );
  }

  void _onTopicsUpdated(
    TopicsUpdated event,
    Emitter<TopicsState> emit,
  ) {
    // 📚 Cast is safe — TopicsUpdated.topics is always List<Topic> from the stream.
    emit(TopicsLoaded(topics: List<Topic>.from(event.topics)));
  }

  Future<void> _onTopicCreated(
    TopicCreated event,
    Emitter<TopicsState> emit,
  ) async {
    // 📚 No emit(TopicsLoading) here — the list stays visible while we write.
    // Showing a loading spinner on the full list for a background write is jarring.
    // The new topic appears automatically when Firestore confirms the write
    // and pushes a new snapshot, which triggers TopicsUpdated → TopicsLoaded.
    try {
      await _repository.createTopic(
        event.title,
        event.authorName,
        event.authorUid,
      );
      // Stream will fire automatically — no manual re-fetch needed.
    } catch (e) {
      emit(TopicsFailure(message: e.toString()));
    }
  }

  @override
  Future<void> close() {
    // 📚 Cancelling here stops the Firestore WebSocket for this subscription.
    // TopicsBloc lives for the entire authenticated session (provided above
    // the navigator in Phase 7), so this runs on sign-out / app close.
    _topicsSubscription?.cancel();
    return super.close();
  }
}
