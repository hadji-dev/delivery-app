import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

// A driver as listed in the "drivers" collection.
class DriverInfo {
  final String id; // Firestore document id
  final String name;
  final String email;

  DriverInfo({required this.id, required this.name, required this.email});
}

// An error with a message we can show to the admin as-is.
class AdminException implements Exception {
  final String message;
  AdminException(this.message);

  @override
  String toString() => message;
}

// Admin actions on drivers.
class DriverService {
  static final _drivers = FirebaseFirestore.instance.collection('drivers');

  // All drivers, live, sorted by name.
  static Stream<List<DriverInfo>> all() {
    return _drivers.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => DriverInfo(
                id: d.id,
                name: d.data()['name'] ?? '',
                email: d.data()['email'] ?? '',
              ))
          .toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  // Create the driver's login AND add them to "drivers".
  // Returns a message to show to the admin.
  static Future<String> addDriver({
    required String name,
    required String email,
    required String password,
  }) async {
    email = email.trim().toLowerCase();

    final existing =
        await _drivers.where('email', isEqualTo: email).limit(1).get();
    if (existing.docs.isNotEmpty) {
      throw AdminException('This email is already a driver.');
    }

    // Problem: creating an account with FirebaseAuth.instance would log
    // the ADMIN out and log in as the new driver.
    // Solution: use a second, separate Firebase "app" just for this.
    var createdNewAccount = true;
    try {
      final helperAuth = FirebaseAuth.instanceFor(app: await _helperApp());
      await helperAuth.createUserWithEmailAndPassword(
          email: email, password: password);
      await helperAuth.signOut();
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          // The person already has an account (e.g. a customer or a
          // removed driver): just make it a driver, keep their password.
          createdNewAccount = false;
        case 'invalid-email':
          throw AdminException('That email address is not valid.');
        case 'weak-password':
          throw AdminException('Password must be at least 6 characters.');
        default:
          throw AdminException('Could not create the account (${e.code}).');
      }
    }

    // The document ID is the email: the Firestore security rules use it
    // to check "is this user a driver?" (see firestore.rules).
    await _drivers.doc(email).set({'email': email, 'name': name});

    return createdNewAccount
        ? 'Driver $name added. They can log in now.'
        : 'Driver $name added. This email already had an account, '
            'so they log in with their existing password.';
  }

  // Remove driver access. Their login still exists (the free Firebase
  // plan doesn't let an app delete someone else's account); delete it in
  // Firebase console -> Authentication if needed.
  static Future<void> removeDriver(String id) => _drivers.doc(id).delete();

  // The second Firebase app (created the first time, then reused).
  static Future<FirebaseApp> _helperApp() async {
    const name = 'adminHelper';
    if (Firebase.apps.any((a) => a.name == name)) return Firebase.app(name);
    return Firebase.initializeApp(
        name: name, options: DefaultFirebaseOptions.currentPlatform);
  }
}
