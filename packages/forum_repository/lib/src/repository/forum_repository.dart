import '../models/auth_user.dart';
import '../models/reply.dart';
import '../models/topic.dart';

// 📚 ABSTRACT CLASS = a contract, not an implementation.
// You cannot do: final repo = ForumRepository(); — it won't compile.
// You CAN do: ForumRepository repo = FirebaseForumRepository(); (polymorphism)
// The BLoC stores a ForumRepository reference, so it works with any concrete class
// that satisfies this contract — real Firebase or a Mockito mock.
abstract class ForumRepository {
  // ── Auth ──────────────────────────────────────────────────────────────────

  // 📚 Stream, not Future. Firebase Auth continuously emits the current user
  // (or null) whenever the auth state changes — login, logout, app restart.
  // The AuthBloc subscribes to this once and reacts to every emission.
  Stream<AuthUser?> get authStateChanges;

  // 📚 Future<void>: the call completes (or throws) once. No ongoing listener needed.
  Future<void> signUp(String email, String password, String displayName);
  Future<void> signIn(String email, String password);
  Future<void> signOut();

  // ── Topics ────────────────────────────────────────────────────────────────

  Future<void> createTopic(String title, String authorName, String authorUid);

  // 📚 Stream<List<Topic>>: Firestore .snapshots() re-emits the full list every time
  // any document in the collection changes. The BLoC subscribes once and automatically
  // gets a new state whenever any topic is added — no polling, no manual refresh.
  Stream<List<Topic>> getTopics();

  // ── Replies ───────────────────────────────────────────────────────────────

  Future<void> createReply(
    String topicId,
    String content,
    String authorName,
    String authorUid,
  );

  // 📚 topicId is required because replies live in a subcollection:
  // /topics/{topicId}/replies — you must know which topic you're listening to.
  Stream<List<Reply>> getReplies(String topicId);
}
