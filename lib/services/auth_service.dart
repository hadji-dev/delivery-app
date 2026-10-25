import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'cart.dart';

// The three kinds of users.
class Roles {
  static const customer = 'customer';
  static const driver = 'driver';
  static const admin = 'admin';
}

// Who is logged in: name + role (+ saved delivery location for customers).
//  - Customers sign up in the app; their profile is saved in
//    Firestore under users/{uid}.
//  - Drivers are added by the admin (in the app's admin screens):
//    an account in Firebase Authentication + a document in the
//    "drivers" collection with their email and name.
//  - Admins are added by hand in the Firebase console the same way,
//    in the "admins" collection (see README.md).
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;

  // The Firestore document holding this profile
  // (users/{uid} for customers, drivers/{id} for drivers).
  final DocumentReference<Map<String, dynamic>> ref;

  // Customers only: where they want their food delivered.
  // Chosen on the map; null until they pick one.
  final String? deliveryAddress;
  final double? deliveryLat;
  final double? deliveryLng;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.ref,
    this.deliveryAddress,
    this.deliveryLat,
    this.deliveryLng,
  });

  bool get isDriver => role == Roles.driver;
  bool get isAdmin => role == Roles.admin;
  bool get hasDeliveryLocation => deliveryLat != null && deliveryLng != null;
}

// All login / sign-up / profile logic in one place.
class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _users = FirebaseFirestore.instance.collection('users');
  static final _drivers = FirebaseFirestore.instance.collection('drivers');
  static final _admins = FirebaseFirestore.instance.collection('admins');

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

  static Future<void> logout() {
    Cart.instance.clear(); // the next user must not see this user's carts
    return _auth.signOut();
  }

  // Find out who the logged-in user is (emits null while still unknown),
  // and keep emitting a fresh AppUser whenever their profile changes
  // (e.g. after they change their name or delivery location).
  //
  // "async*" makes this a function that produces a Stream:
  // each "yield" sends one value to whoever listens.
  static Stream<AppUser?> profileStream(User user) async* {
    // 1) Is this email in "admins"? -> admin.
    // 2) Else, is it in "drivers"? -> driver.
    // Firebase Auth stores emails in lower case, so compare in lower case.
    final email = (user.email ?? '').toLowerCase();
    final staffCollections = {Roles.admin: _admins, Roles.driver: _drivers};
    for (final entry in staffCollections.entries) {
      final role = entry.key;
      final docs =
          await entry.value.where('email', isEqualTo: email).limit(1).get();
      if (docs.docs.isEmpty) continue; // not in this collection

      final ref = docs.docs.first.reference;
      yield* ref.snapshots().map((doc) {
        final data = doc.data();
        if (data == null) return null; // removed while logged in
        return AppUser(
          uid: user.uid,
          name: data['name'] ?? email,
          email: email,
          role: role,
          ref: ref,
        );
      });
      return;
    }

    // 3) Otherwise it's a customer: watch their profile in "users".
    // We listen instead of reading once because right after sign-up the
    // user is logged in a split second *before* the profile is saved.
    final ref = _users.doc(user.uid);
    yield* ref.snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return AppUser(
        uid: user.uid,
        name: data['name'] ?? '',
        email: data['email'] ?? user.email ?? '',
        // Only the "drivers" collection can make someone a driver,
        // so anyone found here is a customer.
        role: Roles.customer,
        ref: ref,
        deliveryAddress: data['deliveryAddress'],
        deliveryLat: (data['deliveryLat'] as num?)?.toDouble(),
        deliveryLng: (data['deliveryLng'] as num?)?.toDouble(),
      );
    });
  }

  // ---------- Profile changes ----------

  static Future<void> updateName(AppUser user, String name) {
    return user.ref.update({'name': name});
  }

  static Future<void> saveDeliveryLocation(
      AppUser user, double lat, double lng, String address) {
    return user.ref.update({
      'deliveryLat': lat,
      'deliveryLng': lng,
      'deliveryAddress': address,
    });
  }

  // Firebase only lets you change a password if you logged in recently,
  // so we first "re-log in" with the current password, then change it.
  static Future<void> changePassword(
      String currentPassword, String newPassword) async {
    final user = _auth.currentUser!;
    final cred = EmailAuthProvider.credential(
        email: user.email!, password: currentPassword);
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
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
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'No internet connection.';
      }
    }
    // Anything else (e.g. Firebase's internal "channel-error") would show
    // a confusing technical message, so show a general one instead.
    return 'Something went wrong. Please check your details and try again.';
  }
}
