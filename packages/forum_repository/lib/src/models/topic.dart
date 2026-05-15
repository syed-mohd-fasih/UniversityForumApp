import 'package:cloud_firestore/cloud_firestore.dart';

// 📚 We import cloud_firestore HERE (inside the package) so the BLoC layer never has to.
// This is the isolation that makes the architecture testable.
class Topic {
  final String id;
  final String title;
  final String authorName;
  final String authorUid;
  final DateTime createdAt;
  final int replyCount;

  const Topic({
    required this.id,
    required this.title,
    required this.authorName,
    required this.authorUid,
    required this.createdAt,
    required this.replyCount,
  });

  // 📚 factory constructor: reads raw Firestore data and returns a typed Topic.
  // DocumentSnapshot is the object Firestore gives you for a single document.
  // doc.id is the auto-generated document ID (e.g. "aBc123xyz").
  // doc.data() returns Map<String, dynamic>? — we cast it because we trust our own schema.
  factory Topic.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Topic(
      id: doc.id, // 📚 the document ID lives on the snapshot, not inside data()
      title: data['title'] as String,
      authorName: data['authorName'] as String,
      authorUid: data['authorUid'] as String,
      // 📚 Firestore stores timestamps as its own Timestamp type, not Dart's DateTime.
      // .toDate() converts it. If null (doc written without timestamp), use epoch as fallback.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0),
      replyCount: (data['replyCount'] as int?) ?? 0,
    );
  }

  // 📚 toMap() serialises the model back to a plain Map for writing to Firestore.
  // Notice: createdAt is OMITTED here. The repository uses FieldValue.serverTimestamp()
  // instead of DateTime.now() — server timestamps are immune to wrong device clocks.
  Map<String, dynamic> toMap() => {
        'title': title,
        'authorName': authorName,
        'authorUid': authorUid,
        'replyCount': replyCount,
        // createdAt is added by the repository layer, not here
      };
}
