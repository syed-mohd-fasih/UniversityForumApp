import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import 'replies_event.dart';
import 'replies_state.dart';

class RepliesBloc extends Bloc<RepliesEvent, RepliesState> {
  final ForumRepository _repository;
  StreamSubscription<List<Reply>>? _repliesSubscription;

  RepliesBloc({required ForumRepository repository})
      : _repository = repository,
        super(const RepliesInitial()) {
    on<RepliesSubscriptionRequested>(_onSubscriptionRequested);
    on<RepliesUpdated>(_onRepliesUpdated);
    on<ReplyCreated>(_onReplyCreated);
  }

  void _onSubscriptionRequested(
    RepliesSubscriptionRequested event,
    Emitter<RepliesState> emit,
  ) {
    emit(const RepliesLoading());
    _repliesSubscription?.cancel();
    // 📚 getReplies(topicId) opens a subcollection subscription:
    // /topics/{topicId}/replies — only this topic's replies are fetched.
    // A new RepliesBloc is created per TopicDetailScreen, so the topicId
    // is fixed for the lifetime of this BLoC instance.
    _repliesSubscription = _repository.getReplies(event.topicId).listen(
      (replies) => add(RepliesUpdated(replies)),
      onError: (_) => add(const RepliesUpdated([])),
    );
  }

  void _onRepliesUpdated(
    RepliesUpdated event,
    Emitter<RepliesState> emit,
  ) {
    emit(RepliesLoaded(replies: List<Reply>.from(event.replies)));
  }

  Future<void> _onReplyCreated(
    ReplyCreated event,
    Emitter<RepliesState> emit,
  ) async {
    try {
      await _repository.createReply(
        event.topicId,
        event.content,
        event.authorName,
        event.authorUid,
      );
      // 📚 createReply also increments replyCount via WriteBatch (Phase 3).
      // The getReplies stream fires automatically with the new reply included.
    } catch (e) {
      emit(RepliesFailure(message: e.toString()));
    }
  }

  @override
  Future<void> close() {
    // 📚 RepliesBloc is scoped to TopicDetailScreen. When the user navigates
    // back, BlocProvider disposes this BLoC and close() is called.
    // This cancels the Firestore subcollection subscription immediately —
    // no lingering WebSocket for a screen the user has left.
    _repliesSubscription?.cancel();
    return super.close();
  }
}
