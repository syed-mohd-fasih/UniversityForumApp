// 📚 BARREL FILE — the single public surface of this package.
// Everything in lib/src/ is private implementation detail.
// External code writes ONE import and gets everything below.
//
// import 'package:forum_repository/forum_repository.dart';

// Models
export 'src/models/auth_user.dart';
export 'src/models/topic.dart';
export 'src/models/reply.dart';

// Repository interface (abstract class)
// 📚 We export the ABSTRACT class — the BLoC depends on this, not the concrete impl.
export 'src/repository/forum_repository.dart';

// Concrete Firebase implementation
// 📚 Also exported so main.dart / app.dart can instantiate it once and inject it
// into BLoCs via BlocProvider. The BLoC receives it typed as ForumRepository.
export 'src/repository/firebase_forum_repository.dart';
