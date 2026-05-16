import 'package:flutter/material.dart';
import 'package:forum_repository/forum_repository.dart';

// 📚 StatefulWidget because we need local _pressed state to drive the animation.
// The Topic data itself lives in the BLoC — we only own the transient UI state here.
class TopicCard extends StatefulWidget {
  final Topic topic;
  final VoidCallback onTap;

  const TopicCard({super.key, required this.topic, required this.onTap});

  @override
  State<TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<TopicCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 📚 GestureDetector gives us fine-grained tap lifecycle events.
    // onTapDown fires immediately (finger touches screen).
    // onTapUp fires when finger lifts — we call onTap() here, not in onTapDown,
    // so the animation visibly completes before navigation happens.
    // onTapCancel fires if the gesture is stolen (e.g. scroll started).
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      // 📚 AnimatedContainer tweens any of its properties whenever they change.
      // `transform` takes a Matrix4 — we scale down slightly on press to give
      // tactile feedback. No AnimationController needed: Flutter manages the
      // interpolation internally. That is what "implicit animation" means.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()
          ..scaleByDouble(_pressed ? 0.97 : 1.0, _pressed ? 0.97 : 1.0, 1.0, 1.0),
        // 📚 transformAlignment: Alignment.center means the scale shrinks
        // toward the card's center, not its top-left corner.
        transformAlignment: Alignment.center,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.topic.title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14),
                    const SizedBox(width: 4),
                    Text(widget.topic.authorName,
                        style: theme.textTheme.bodySmall),
                    const Spacer(),
                    const Icon(Icons.chat_bubble_outline, size: 14),
                    const SizedBox(width: 4),
                    Text('${widget.topic.replyCount}',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    Text(
                      _timeAgo(widget.topic.createdAt),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
