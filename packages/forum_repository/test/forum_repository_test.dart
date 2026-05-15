import 'package:flutter_test/flutter_test.dart';
import 'package:forum_repository/forum_repository.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// 📚 @GenerateMocks is read by build_runner at build time.
// It inspects ForumRepository's abstract methods and generates a
// MockForumRepository class into 'forum_repository_test.mocks.dart'.
// Run: flutter pub run build_runner build   (from packages/forum_repository/)
import 'forum_repository_test.mocks.dart';

@GenerateMocks([ForumRepository])
void main() {
  // 📚 MockForumRepository is the generated class. It implements ForumRepository
  // but every method is a no-op stub until we configure it with when(...).
  late MockForumRepository mockRepo;

  // 📚 setUp runs before EVERY test. Creating a fresh mock each time ensures
  // stubs from one test don't bleed into the next.
  setUp(() {
    mockRepo = MockForumRepository();
  });

  // ── Helper data ──────────────────────────────────────────────────────────
  // 📚 We use the const constructor directly — no DocumentSnapshot needed in tests.
  // This is only possible because our models are plain Dart classes.
  final topic1 = Topic(
    id: 't1',
    title: 'Flutter BLoC Tips',
    authorName: 'Alice',
    authorUid: 'uid1',
    createdAt: DateTime(2024),
    replyCount: 2,
  );
  final topic2 = Topic(
    id: 't2',
    title: 'Firebase vs REST',
    authorName: 'Bob',
    authorUid: 'uid2',
    createdAt: DateTime(2024),
    replyCount: 0,
  );

  // ── Test 1: signIn success ────────────────────────────────────────────────
  test('signIn — success: stub returns void, verify called with correct args',
      () async {
    // 📚 thenAnswer((_) async {}) stubs a Future<void> method.
    // thenReturn(null) would NOT work here — it doesn't wrap null in a Future,
    // so await would have nothing to await and Dart would throw a type error.
    when(mockRepo.signIn('test@nuces.pk', 'password123'))
        .thenAnswer((_) => Future<void>.value());

    // Call the method as the BLoC would.
    await mockRepo.signIn('test@nuces.pk', 'password123');

    // 📚 verify() asserts the method was invoked exactly once with those arguments.
    // If it was never called, or called with different args, the test fails.
    verify(mockRepo.signIn('test@nuces.pk', 'password123')).called(1);
  });

  // ── Test 2: signIn failure ────────────────────────────────────────────────
  test('signIn — failure: stub throws, verify exception propagates', () async {
    // 📚 thenThrow throws *synchronously* — the stub throws before returning a Future.
    // For a Future-returning method, the caller never gets a Future to await.
    // The correct pattern for async error testing is thenAnswer + Future.error():
    // this makes signIn() return a Future that *completes with* an error,
    // exactly like how FirebaseAuthException propagates in production.
    when(mockRepo.signIn(any, any))
        .thenAnswer((_) => Future.error(Exception('wrong-password')));

    // 📚 expectLater works with Futures. throwsA(isA<X>()) matches any thrown type X.
    await expectLater(
      mockRepo.signIn('bad@email.com', 'wrongpw'),
      throwsA(isA<Exception>()),
    );
  });

  // ── Test 3: getTopics stream ──────────────────────────────────────────────
  test('getTopics — stub returns stream with 2 topics, verify count', () async {
    // 📚 Stream.value([...]) creates a Stream that emits one event then closes.
    // In production, Firestore keeps the stream open. For tests, a single emission is enough.
    // thenAnswer is used (not thenReturn) because each call to getTopics() should
    // create a *new* stream — thenAnswer re-runs the lambda on each call.
    when(mockRepo.getTopics())
        .thenAnswer((_) => Stream.value([topic1, topic2]));

    final topics = await mockRepo.getTopics().first;

    expect(topics.length, 2);
    expect(topics[0].title, 'Flutter BLoC Tips');
    expect(topics[1].id, 't2');
    verify(mockRepo.getTopics()).called(1);
  });

  // ── Test 4: createTopic ───────────────────────────────────────────────────
  test('createTopic — verify called with non-empty title', () async {
    when(mockRepo.createTopic(any, any, any)).thenAnswer((_) => Future<void>.value());

    await mockRepo.createTopic('BLoC Deep Dive', 'Alice', 'uid1');

    // 📚 captureAny captures the actual argument passed, for inspecting in the test.
    // Here we use a regular verify to assert the exact title was passed.
    final captured = verify(
      mockRepo.createTopic(captureAny, captureAny, captureAny),
    ).captured;

    // captured is a flat List of all captured args across all matched calls.
    expect(captured[0], isNotEmpty);          // title is not empty
    expect(captured[0], 'BLoC Deep Dive');    // title is correct
    expect(captured[1], 'Alice');             // authorName
    expect(captured[2], 'uid1');              // authorUid
  });

  // ── Test 5: createReply ───────────────────────────────────────────────────
  test('createReply — verify called with correct topicId', () async {
    when(mockRepo.createReply(any, any, any, any))
        .thenAnswer((_) => Future<void>.value());

    await mockRepo.createReply('t1', 'Great post!', 'Bob', 'uid2');

    // 📚 The first argument is topicId. Capturing all four args lets us assert
    // each one — the exam question might ask "how do you verify argument values?"
    final captured = verify(
      mockRepo.createReply(
          captureAny, captureAny, captureAny, captureAny),
    ).captured;

    expect(captured[0], 't1');          // topicId matches
    expect(captured[1], 'Great post!'); // content
    expect(captured[2], 'Bob');         // authorName
    expect(captured[3], 'uid2');        // authorUid
  });
}
