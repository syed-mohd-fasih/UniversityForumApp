import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/replies/replies_bloc.dart';
import '../blocs/replies/replies_event.dart';
import '../blocs/replies/replies_state.dart';
import '../widgets/error_snackbar.dart';
import '../widgets/reply_card.dart';

class TopicDetailScreen extends StatelessWidget {
  final Topic topic;
  const TopicDetailScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return BlocListener<RepliesBloc, RepliesState>(
      listener: (context, state) {
        if (state is RepliesFailure) showErrorSnackBar(context, state.message);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(topic.title)),
        body: Column(
          children: [
            // Topic header
            _TopicHeader(topic: topic),
            const Divider(height: 1),
            // Replies list
            Expanded(
              child: BlocBuilder<RepliesBloc, RepliesState>(
                builder: (context, state) {
                  if (state is RepliesLoading || state is RepliesInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is RepliesFailure) {
                    return Center(child: Text(state.message));
                  }
                  if (state is RepliesLoaded) {
                    if (state.replies.isEmpty) {
                      return const Center(
                        child: Text('No replies yet.\nStart the discussion!',
                            textAlign: TextAlign.center),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.replies.length,
                      itemBuilder: (_, i) =>
                          ReplyCard(reply: state.replies[i]),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: _ReplyBar(topicId: topic.id),
      ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  final Topic topic;
  const _TopicHeader({required this.topic});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(topic.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14),
              const SizedBox(width: 4),
              Text(topic.authorName, style: theme.textTheme.bodySmall),
              const SizedBox(width: 16),
              const Icon(Icons.access_time, size: 14),
              const SizedBox(width: 4),
              Text(_fmt(topic.createdAt), style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

// 📚 The reply input bar at the bottom — StatefulWidget for the text controller.
class _ReplyBar extends StatefulWidget {
  final String topicId;
  const _ReplyBar({required this.topicId});

  @override
  State<_ReplyBar> createState() => _ReplyBarState();
}

class _ReplyBarState extends State<_ReplyBar> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;
    context.read<RepliesBloc>().add(ReplyCreated(
          topicId: widget.topicId,
          content: text,
          authorName: authState.user.displayName,
          authorUid: authState.user.uid,
        ));
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottomInset),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              decoration: const InputDecoration(
                hintText: 'Write a reply…',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            icon: const Icon(Icons.send),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
