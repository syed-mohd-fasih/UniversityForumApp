// 📚 This model is a plain Dart class — no Firebase import here.
// It wraps only the user fields our app actually needs, decoupled from
// Firebase's own User type. If we ever swap auth providers, this class stays unchanged.
class AuthUser {
  final String uid;
  final String email;
  final String displayName;

  // 📚 const constructor: every field is final → the whole object is compile-time
  // immutable. Dart can share a single instance across the app safely.
  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}
