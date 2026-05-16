import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forum_repository/forum_repository.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/auth/auth_event.dart';
import 'blocs/replies/replies_bloc.dart';
import 'blocs/replies/replies_event.dart';
import 'blocs/topics/topics_bloc.dart';
import 'blocs/topics/topics_event.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/topic_detail_screen.dart';
import 'screens/topics_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // 📚 RepositoryProvider makes FirebaseForumRepository available anywhere below
    // this widget via context.read<ForumRepository>(). Route builders use this to
    // create BLoCs without passing the repository around manually.
    return RepositoryProvider<ForumRepository>(
      create: (_) => FirebaseForumRepository(),
      child: Builder(builder: (context) {
        return BlocProvider(
          // 📚 ..add(AuthStarted()) is Dart's cascade — equivalent to:
          //   final bloc = AuthBloc(...); bloc.add(AuthStarted()); return bloc;
          // The subscription to authStateChanges starts immediately at app launch.
          create: (_) => AuthBloc(
            repository: context.read<ForumRepository>(),
          )..add(const AuthStarted()),
          child: MaterialApp(
            title: 'University Forums',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.indigo,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: const SplashScreen(),
            // 📚 onGenerateRoute handles named navigation.
            // We generate BLoCs here so each route gets a fresh or shared instance.
            onGenerateRoute: (settings) =>
                _generateRoute(context, settings),
          ),
        );
      }),
    );
  }

  Route<dynamic>? _generateRoute(
      BuildContext context, RouteSettings settings) {
    final repository = context.read<ForumRepository>();

    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case '/signup':
        return MaterialPageRoute(builder: (_) => const SignupScreen());

      case '/topics':
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            // 📚 TopicsBloc is created AND subscribed here — only after the user
            // has authenticated and SplashScreen navigates to /topics.
            // This prevents unauthenticated Firestore reads.
            create: (_) => TopicsBloc(repository: repository)
              ..add(const TopicsSubscriptionRequested()),
            child: const TopicsScreen(),
          ),
        );

      case '/topic-detail':
        final topic = settings.arguments as Topic;
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            // 📚 RepliesBloc is scoped to this route. When the user pops back,
            // Flutter disposes the route → BlocProvider calls close() on RepliesBloc
            // → subscription cancelled. No lingering Firestore WebSocket.
            create: (_) => RepliesBloc(repository: repository)
              ..add(RepliesSubscriptionRequested(topicId: topic.id)),
            child: TopicDetailScreen(topic: topic),
          ),
        );

      default:
        return null;
    }
  }
}
