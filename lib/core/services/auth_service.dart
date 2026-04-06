import 'package:firebase_auth/firebase_auth.dart';

import '../config/app_config.dart';
import 'owner_access_policy.dart';

class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;
  final OwnerAccessPolicy _policy = const OwnerAccessPolicy();

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool isOwner(User? user) => _policy.isOwnerEmail(user?.email);

  Future<void> signInOwner(String password) {
    return _auth.signInWithEmailAndPassword(
      email: AppConfig.ownerEmail,
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();
}
