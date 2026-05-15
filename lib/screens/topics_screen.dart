import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/topics/topics_bloc.dart';
import '../blocs/topics/topics_event.dart';
import '../blocs/topics/topics_state.dart';
import '../widgets/error_snackbar.dart';
import '../widgets/topic_card.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TopicsBloc, TopicsState>(
      listener: (context, state) {
        if (state is TopicsFailure) showErrorSnackBar(context, state.message);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('University Forums'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              // 📚 context.read — dispatch event without subscribing to state.
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
        body: BlocBuilder<TopicsBloc, TopicsState>(
          // 📚 BlocBuilder rebuilds only when state changes.
          // builder must be a pure function of state — no side effects here.
          builder: (context, state) {
            if (state is TopicsLoading || state is TopicsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is TopicsFailure) {
              return Center(child: Text(state.message));
            }
            if (state is TopicsLoaded) {
              if (state.topics.isEmpty) {
                return const Center(
                  child: Text('No topics yet.\nBe the first to post!',
                      textAlign: TextAlign.center),
                );
              }
              return ListView.builder(
                itemCount: state.topics.length,
                itemBuilder: (context, index) {
                  final topic = state.topics[index];
                  return TopicCard(
                    topic: topic,
                    onTap: () => Navigator.of(context).pushNamed(
                      '/topic-detail',
                      // 📚 arguments passes the Topic to the route builder in app.dart
                      // which uses it to subscribe RepliesBloc to the correct topicId.
                      arguments: topic,
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('New Topic'),
          onPressed: () => _showNewTopicSheet(context),
        ),
      ),
    );
  }

  void _showNewTopicSheet(BuildContext outerContext) {
    showModalBottomSheet(
      context: outerContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        // 📚 BlocProvider.value passes the EXISTING TopicsBloc instance into the
        // bottom sheet's context. Without this, context.read<TopicsBloc>() inside
        // the sheet would throw "BLoC not found" because the sheet is a new route.
        return BlocProvider.value(
          value: outerContext.read<TopicsBloc>(),
          child: _NewTopicSheet(
            // Pass the current user from AuthBloc before the sheet opens.
            user: (outerContext.read<AuthBloc>().state as AuthAuthenticated).user,
          ),
        );
      },
    );
  }
}

class _NewTopicSheet extends StatefulWidget {
  final AuthUser user;
  const _NewTopicSheet({required this.user});

  @override
  State<_NewTopicSheet> createState() => _NewTopicSheetState();
}

class _NewTopicSheetState extends State<_NewTopicSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<TopicsBloc>().add(TopicCreated(
          title: _titleCtrl.text.trim(),
          authorName: widget.user.displayName,
          authorUid: widget.user.uid,
        ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // viewInsets.bottom pushes the sheet up above the keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New Topic',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Topic title',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: const Text('Post Topic'),
            ),
          ],
        ),
      ),
    );
  }
}
