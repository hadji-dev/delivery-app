import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// The two kinds of users.
class Roles {
  static const customer = 'customer';
  static const driver = 'driver';
}

// Who is logged in: name + role.
//  - Customers sign up in the app; their profile is saved in
//    Firestore under users/{uid}.
//  - Drivers are added by hand by the admin (see README.md):
//    an account in Firebase Authentication + a document in the
//    "drivers" collection with their email and name.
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
  static final _drivers = FirebaseFirestore.instance.collection('drivers');

  // Emits the logged-in Firebase user, or null when logged out.
  static Stream<User?> authChanges() => _auth.authStateChanges();

  // Sign-up in the app is for customers only.
  static Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    // Save the profile (name + role) next to the account.
    await _users.doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'role': Roles.customer,
    });
  }

  static Future<void> login(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<void> logout() => _auth.signOut();

  // Find out who the logged-in user is (emits null while still unknown).
  //
  // "async*" makes this a function that produces a Stream:
  // each "yield" sends one value to whoever listens.
  static Stream<AppUser?> profileStream(User user) async* {
    // 1) Is this email in the "drivers" collection? -> driver.
    // Firebase Auth stores emails in lower case, so compare in lower case.
    final email = (user.email ?? '').toLowerCase();
    final driverDocs =
        await _drivers.where('email', isEqualTo: email).limit(1).get();
    if (driverDocs.docs.isNotEmpty) {
      final data = driverDocs.docs.first.data();
      yield AppUser(
        uid: user.uid,
        name: data['name'] ?? email,
        email: email,
        role: Roles.driver,
      );
      return;
    }

    // 2) Otherwise it's a customer: watch their profile in "users".
    // We listen instead of reading once because right after sign-up the
    // user is logged in a split second *before* the profile is saved.
    yield* _users.doc(user.uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return AppUser(
        uid: user.uid,
        name: data['name'] ?? '',
        email: data['email'] ?? user.email ?? '',
        // Only the "drivers" collection can make someone a driver,
        // so anyone found here is a customer.
        role: Roles.customer,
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
