import 'package:equatable/equatable.dart';

abstract class RepliesEvent extends Equatable {
  const RepliesEvent();
  @override
  List<Object?> get props => [];
}

// Dispatched by TopicDetailScreen on build, carrying the topicId to subscribe to.
class RepliesSubscriptionRequested extends RepliesEvent {
  final String topicId;
  const RepliesSubscriptionRequested({required this.topicId});
  @override
  List<Object?> get props => [topicId];
}

// 📚 INTERNAL — same bridge pattern as TopicsUpdated and AuthUserChanged.
class RepliesUpdated extends RepliesEvent {
  final List replies;
  const RepliesUpdated(this.replies);
  @override
  List<Object?> get props => [replies];
}

// Dispatched by the reply input field on submit.
class ReplyCreated extends RepliesEvent {
  final String topicId;
  final String content;
  final String authorName;
  final String authorUid;
  const ReplyCreated({
    required this.topicId,
    required this.content,
    required this.authorName,
    required this.authorUid,
  });
  @override
  List<Object?> get props => [topicId, content, authorName, authorUid];
}
