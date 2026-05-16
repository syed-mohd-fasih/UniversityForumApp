import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/replies/replies_bloc.dart';
import '../blocs/replies/replies_event.dart';
import '../blocs/topics/topics_bloc.dart';
import '../blocs/topics/topics_event.dart';
import '../blocs/topics/topics_state.dart';
import '../widgets/error_snackbar.dart';
import '../widgets/topic_card.dart';
import 'topic_detail_screen.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TopicsBloc, TopicsState>(
          listener: (context, state) {
            if (state is TopicsFailure) showErrorSnackBar(context, state.message);
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthUnauthenticated) {
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (_) => false);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('University Forums'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
        body: BlocBuilder<TopicsBloc, TopicsState>(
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
              // 📚 LayoutBuilder gives us the parent's BoxConstraints at build time.
              // constraints.maxWidth is how wide this widget is allowed to be.
              // We use this to switch between a single-column (phone) and
              // master-detail (tablet/wide window) layout — no platform checks needed.
              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 600) {
                    return _WideBody(topics: state.topics);
                  }
                  return _AnimatedTopicsList(
                    topics: state.topics,
                    onTap: (topic) => Navigator.of(context).pushNamed(
                      '/topic-detail',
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
        return BlocProvider.value(
          value: outerContext.read<TopicsBloc>(),
          child: _NewTopicSheet(
            user: (outerContext.read<AuthBloc>().state as AuthAuthenticated).user,
          ),
        );
      },
    );
  }
}

// ─── AnimatedList ────────────────────────────────────────────────────────────

// 📚 AnimatedList differs from ListView.builder in one key way: it holds a
// GlobalKey<AnimatedListState> that you can call insertItem() on.
// When you call insertItem(i), Flutter runs the itemBuilder with a 0→1 Animation
// just for that new item, letting you drive a SlideTransition or FadeTransition.
// For the initial items (initialItemCount), the animation is already completed
// (value = 1.0), so they appear instantly — only truly new items animate.
class _AnimatedTopicsList extends StatefulWidget {
  final List<Topic> topics;
  final void Function(Topic) onTap;
  const _AnimatedTopicsList({required this.topics, required this.onTap});

  @override
  State<_AnimatedTopicsList> createState() => _AnimatedTopicsListState();
}

class _AnimatedTopicsListState extends State<_AnimatedTopicsList> {
  // 📚 GlobalKey<AnimatedListState> is the handle we use to call insertItem().
  // It survives widget rebuilds so we can drive animations imperatively.
  final _listKey = GlobalKey<AnimatedListState>();
  late List<Topic> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.topics);
  }

  @override
  void didUpdateWidget(_AnimatedTopicsList old) {
    super.didUpdateWidget(old);
    // 📚 didUpdateWidget fires when the parent rebuilds with new props — here,
    // when TopicsBloc emits a new TopicsLoaded state with a freshly created topic.
    // We find the new topic by id and insert it at the correct index, triggering
    // the slide-in animation only for that item.
    final existingIds = _items.map((t) => t.id).toSet();
    for (var i = 0; i < widget.topics.length; i++) {
      final topic = widget.topics[i];
      if (!existingIds.contains(topic.id)) {
        _items.insert(i, topic);
        _listKey.currentState?.insertItem(
          i,
          duration: const Duration(milliseconds: 350),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _listKey,
      initialItemCount: _items.length,
      itemBuilder: (context, index, animation) {
        // 📚 animation is the 0→1 value provided by insertItem().
        // We chain it through a Tween and a CurveTween so the card slides in
        // from slightly above its final position along an easeOut curve.
        return SlideTransition(
          position: animation.drive(
            Tween(begin: const Offset(0, -0.3), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOut)),
          ),
          child: TopicCard(
            topic: _items[index],
            onTap: () => widget.onTap(_items[index]),
          ),
        );
      },
    );
  }
}

// ─── Wide (tablet) layout ────────────────────────────────────────────────────

// 📚 StatefulWidget here because we need to track _selectedTopic locally.
// This is pure UI state (which panel to show) — it doesn't belong in the BLoC.
class _WideBody extends StatefulWidget {
  final List<Topic> topics;
  const _WideBody({required this.topics});

  @override
  State<_WideBody> createState() => _WideBodyState();
}

class _WideBodyState extends State<_WideBody> {
  Topic? _selectedTopic;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<ForumRepository>();
    return Row(
      children: [
        SizedBox(
          width: 360,
          child: _AnimatedTopicsList(
            topics: widget.topics,
            // On wide screens, tapping selects the topic in the right panel
            // instead of navigating to a new route.
            onTap: (topic) => setState(() => _selectedTopic = topic),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _selectedTopic == null
              ? const Center(child: Text('Select a topic to start reading'))
              : BlocProvider(
                  // 📚 ValueKey forces Flutter to dispose and recreate this
                  // BlocProvider whenever the selected topic changes.
                  // Without it, the existing RepliesBloc would not re-subscribe
                  // to the new topicId — the right panel would show stale replies.
                  key: ValueKey(_selectedTopic!.id),
                  create: (_) => RepliesBloc(repository: repository)
                    ..add(RepliesSubscriptionRequested(
                        topicId: _selectedTopic!.id)),
                  child: TopicDetailScreen(topic: _selectedTopic!),
                ),
        ),
      ],
    );
  }
}

// ─── New Topic sheet ──────────────────────────────────────────────────────────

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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New Topic', style: Theme.of(context).textTheme.titleLarge),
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
