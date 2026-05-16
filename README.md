# University Forums App

A university forum app built with Flutter and Firebase as Assignment #2 for *Software for Mobile Devices* at FAST NUCES.

Users can sign up, create forum topics, and reply to each other in real time.

---

## Features

- Email/password authentication
- Create and browse forum topics
- Add replies to topics
- Real-time updates via Firestore streams
- Author names and timestamps on all posts
- Dark Material 3 UI with implicit animations
- Responsive layout (master-detail on screens wider than 600px)

---

## Architecture

```
UniversityForumApp/
│
├── packages/
│   └── forum_repository/               ← Local Flutter package (all Firebase code lives here)
│       ├── lib/src/
│       │   ├── models/
│       │   │   ├── auth_user.dart
│       │   │   ├── topic.dart
│       │   │   └── reply.dart
│       │   ├── repository/
│       │   │   ├── forum_repository.dart          ← Abstract interface
│       │   │   └── firebase_forum_repository.dart ← Concrete Firebase implementation
│       │   └── auth/
│       │       └── firebase_auth_service.dart
│       └── test/
│           └── forum_repository_test.dart         ← Mockito unit tests
│
├── lib/
│   ├── main.dart
│   ├── app.dart                        ← MaterialApp + routing + BlocProviders
│   ├── blocs/
│   │   ├── auth/                       ← AuthBloc, AuthEvent, AuthState
│   │   ├── topics/                     ← TopicsBloc, TopicsEvent, TopicsState
│   │   └── replies/                    ← RepliesBloc, RepliesEvent, RepliesState
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── topics_screen.dart
│   │   └── topic_detail_screen.dart
│   └── widgets/
│       ├── topic_card.dart
│       ├── reply_card.dart
│       ├── loading_overlay.dart
│       └── error_snackbar.dart
│
└── firestore.rules
```

### BLoC Event → State Flow

```
[UI Widget]
    │
    │  context.read<TopicsBloc>().add(TopicsSubscriptionRequested())
    ▼
[TopicsBloc]
    │
    │  repository.getTopics()   ← abstract interface, never imports Firestore directly
    ▼
[ForumRepository]  (abstract class)
    │
    │  FirebaseForumRepository  ← real implementation
    │  MockForumRepository      ← Mockito test implementation
    ▼
[Firestore .snapshots()]
    │
    │  emits QuerySnapshot on every data change
    ▼
[BLoC emits TopicsLoaded(topics)]
    │
    ▼
[BlocBuilder rebuilds AnimatedList]
```

The BLoC layer never imports `cloud_firestore`. Only `forum_repository` does. This separation is why Mockito can stub the repository in tests — a fake implementation is injected instead of the real Firebase one.

---

## Firestore Data Model

```
topics/                       (collection)
└── {topicId}                 (document)
    ├── title:       String
    ├── authorName:  String
    ├── authorUid:   String
    ├── createdAt:   Timestamp
    ├── replyCount:  int
    │
    └── replies/              (subcollection)
        └── {replyId}
            ├── content:     String
            ├── authorName:  String
            ├── authorUid:   String
            └── createdAt:   Timestamp
```

---

## Setup

### Prerequisites

- Flutter SDK (stable channel)
- Android SDK with build-tools and platform tools
- A Firebase project with Firestore and Authentication enabled

### Firebase Configuration

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Email/Password** under Authentication → Sign-in method
3. Enable **Firestore Database** in production mode
4. Install the FlutterFire CLI and run:
   ```bash
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` with your project credentials.
5. Deploy the security rules:
   ```bash
   firebase deploy --only firestore:rules
   ```

### Running the App

```bash
# Install dependencies (run in both directories)
flutter pub get
cd packages/forum_repository && flutter pub get

# Run on connected Android device
flutter run

# Build release APK
flutter build apk --release
```

### Running Tests

```bash
cd packages/forum_repository

# Regenerate mocks after any changes to ForumRepository interface
flutter pub run build_runner build

# Run unit tests
flutter test
```

---

## Tech Stack

| Layer | Package |
|---|---|
| State management | `flutter_bloc` ^9.1.1 |
| Firebase Auth | `firebase_auth` ^5.5.2 |
| Firestore | `cloud_firestore` ^5.6.7 |
| Value equality | `equatable` ^2.0.5 |
| Unit testing | `mockito` ^5.4.5 + `build_runner` |
