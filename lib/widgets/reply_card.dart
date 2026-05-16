import 'package:flutter/material.dart';
import 'package:forum_repository/forum_repository.dart';

// 📚 StatefulWidget because we need _opacity local state to trigger the fade-in.
// The reply data is immutable and lives in the BLoC — only the animation state is local.
class ReplyCard extends StatefulWidget {
  final Reply reply;
  const ReplyCard({super.key, required this.reply});

  @override
  State<ReplyCard> createState() => _ReplyCardState();
}

class _ReplyCardState extends State<ReplyCard> {
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    // 📚 addPostFrameCallback runs after the first frame is painted and committed.
    // We can't call setState during build, so we defer to the next frame.
    // Changing _opacity from 0 → 1 triggers AnimatedOpacity to tween over `duration`.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _opacity = 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 📚 AnimatedOpacity is an implicit animation widget — just set `opacity` and
    // Flutter handles the Tween and AnimationController internally.
    // Contrast with FadeTransition, which requires an explicit AnimationController.
    return AnimatedOpacity(
      opacity: _opacity,
      duration: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    widget.reply.authorName.isNotEmpty
                        ? widget.reply.authorName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(widget.reply.authorName,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  _timeAgo(widget.reply.createdAt),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(widget.reply.content,
                  style: theme.textTheme.bodyMedium),
            ),
            const Divider(height: 24),
          ],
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
