import 'package:flutter/material.dart';

// 📚 main() is the entry point Dart calls when the app launches.
// We will add Firebase.initializeApp() here in Phase 3.
void main() {
  runApp(const App());
}

// 📚 App is a StatelessWidget — it never holds mutable state itself.
// All mutable state lives in BLoCs (added in Phases 5-6).
// This file will grow to host BlocProviders and routing in Phase 5+.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Forums',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // 📚 Placeholder home — replaced with SplashScreen in Phase 7.
      home: const Scaffold(
        body: Center(child: Text('Phase 1 scaffold — app is alive.')),
      ),
    );
  }
}
