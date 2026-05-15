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
// 📚 We export the ABSTRACT class but NOT FirebaseForumRepository (added Phase 3).
// The BLoC imports this barrel and sees ForumRepository — never the concrete Firebase class.
export 'src/repository/forum_repository.dart';
