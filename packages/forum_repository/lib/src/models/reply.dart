import 'package:cloud_firestore/cloud_firestore.dart';

class Reply {
  final String id;
  final String content;
  final String authorName;
  final String authorUid;
  final DateTime createdAt;

  const Reply({
    required this.id,
    required this.content,
    required this.authorName,
    required this.authorUid,
    required this.createdAt,
  });

  // 📚 Same factory pattern as Topic. The topicId is NOT stored on the Reply model
  // because replies live inside a subcollection — the topic context is implicit in the path.
  factory Reply.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reply(
      id: doc.id,
      content: data['content'] as String,
      authorName: data['authorName'] as String,
      authorUid: data['authorUid'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0),
    );
  }

  // 📚 Same omission: createdAt is added by the repository with serverTimestamp().
  Map<String, dynamic> toMap() => {
        'content': content,
        'authorName': authorName,
        'authorUid': authorUid,
      };
}
