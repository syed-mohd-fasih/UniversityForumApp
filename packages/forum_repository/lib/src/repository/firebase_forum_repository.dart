import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/firebase_auth_service.dart';
import '../models/auth_user.dart';
import '../models/reply.dart';
import '../models/topic.dart';
import 'forum_repository.dart';

// 📚 'implements' (not 'extends') means we provide EVERY method from scratch.
// No code is inherited from ForumRepository — it has none to inherit.
// The compiler enforces that every abstract method has a body here.
class FirebaseForumRepository implements ForumRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuthService _authService;

  // 📚 Constructor accepts optional injected instances — useful for testing.
  // In production, FirebaseFirestore.instance and default FirebaseAuthService are used.
  FirebaseForumRepository({
    FirebaseFirestore? firestore,
    FirebaseAuthService? authService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _authService = authService ?? FirebaseAuthService();

  // ── Auth ──────────────────────────────────────────────────────────────────

  @override
  Stream<AuthUser?> get authStateChanges => _authService.authStateChanges;

  @override
  Future<void> signUp(String email, String password, String displayName) =>
      _authService.signUp(email, password, displayName);

  @override
  Future<void> signIn(String email, String password) =>
      _authService.signIn(email, password);

  @override
  Future<void> signOut() => _authService.signOut();

  // ── Topics ────────────────────────────────────────────────────────────────

  @override
  Stream<List<Topic>> getTopics() {
    return _firestore
        .collection('topics')
        // 📚 orderBy ensures newest topics appear first in the list.
        // descending: true reverses the natural ascending order.
        .orderBy('createdAt', descending: true)
        // 📚 .snapshots() opens a persistent WebSocket to Firestore.
        // Every time any document in 'topics' is added/updated/deleted,
        // Firestore pushes a new QuerySnapshot down the stream.
        .snapshots()
        // 📚 .map() transforms Stream<QuerySnapshot> → Stream<List<Topic>>.
        // We never await this — map is lazy and runs each time the stream emits.
        .map((querySnapshot) {
      return querySnapshot.docs
          // 📚 Each element in .docs is a QueryDocumentSnapshot, which IS a DocumentSnapshot.
          // Topic.fromFirestore reads doc.id and doc.data() from it.
          .map((doc) => Topic.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<void> createTopic(
      String title, String authorName, String authorUid) async {
    await _firestore.collection('topics').add({
      'title': title,
      'authorName': authorName,
      'authorUid': authorUid,
      // 📚 FieldValue.serverTimestamp() is a sentinel — Firestore replaces it with
      // the server's clock time when it processes the write. Never use DateTime.now()
      // because device clocks are unreliable. Server timestamps also sort correctly
      // across users in different timezones.
      'createdAt': FieldValue.serverTimestamp(),
      'replyCount': 0,
    });
    // 📚 No return value needed. The getTopics() stream will automatically emit
    // an updated list because Firestore detects the new document and pushes a snapshot.
  }

  // ── Replies ───────────────────────────────────────────────────────────────

  @override
  Stream<List<Reply>> getReplies(String topicId) {
    return _firestore
        // 📚 SUBCOLLECTION path: /topics/{topicId}/replies
        // Queries here only load data for ONE topic — other topics' replies
        // are never fetched. This is the idiomatic Firestore one-to-many pattern.
        .collection('topics')
        .doc(topicId)
        .collection('replies')
        .orderBy('createdAt', descending: false) // oldest reply first
        .snapshots()
        .map((qs) => qs.docs.map((doc) => Reply.fromFirestore(doc)).toList());
  }

  @override
  Future<void> createReply(
    String topicId,
    String content,
    String authorName,
    String authorUid,
  ) async {
    // 📚 WriteBatch groups multiple writes into one atomic operation.
    // Either BOTH writes succeed, or NEITHER does — no half-states.
    // Here: write the reply document AND increment replyCount on the parent topic.
    final batch = _firestore.batch();

    final replyRef = _firestore
        .collection('topics')
        .doc(topicId)
        .collection('replies')
        .doc(); // auto-generated ID

    batch.set(replyRef, {
      'content': content,
      'authorName': authorName,
      'authorUid': authorUid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final topicRef = _firestore.collection('topics').doc(topicId);
    // 📚 FieldValue.increment(1) tells Firestore to add 1 server-side.
    // This avoids the read-then-write race condition: if two users post replies
    // simultaneously and both read replyCount=5, both write 6 instead of 7.
    // increment() is an atomic server operation — no race possible.
    batch.update(topicRef, {'replyCount': FieldValue.increment(1)});

    await batch.commit();
  }
}
