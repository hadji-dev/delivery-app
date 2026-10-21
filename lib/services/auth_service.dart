import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// The two kinds of users.
class Roles {
  static const customer = 'customer';
  static const driver = 'driver';
}

// Profile info we save in Firestore under users/{uid}.
// (Firebase Auth only stores email + password, so the name and role
// live in our own "users" collection.)
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isDriver => role == Roles.driver;
}

// All login / sign-up logic in one place.
class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _users = FirebaseFirestore.instance.collection('users');

  // Emits the logged-in Firebase user, or null when logged out.
  static Stream<User?> authChanges() => _auth.authStateChanges();

  static Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    // Save the profile (name + role) next to the account.
    await _users.doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'role': role,
    });
  }

  static Future<void> login(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<void> logout() => _auth.signOut();

  // Watch the profile of the given user (emits null while it doesn't exist).
  // We listen instead of reading once because right after sign-up the
  // user is logged in a split second *before* the profile is saved.
  static Stream<AppUser?> profileStream(User user) {
    return _users.doc(user.uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return AppUser(
        uid: user.uid,
        name: data['name'] ?? '',
        email: data['email'] ?? user.email ?? '',
        role: data['role'] ?? Roles.customer,
      );
    });
  }

  // Turn Firebase error codes into friendly messages.
  static String friendlyError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'That email address is not valid.';
        case 'email-already-in-use':
          return 'An account already exists for that email.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          return 'Wrong email or password.';
        case 'network-request-failed':
          return 'No internet connection.';
      }
      return e.message ?? e.code;
    }
    return e.toString();
  }
}
