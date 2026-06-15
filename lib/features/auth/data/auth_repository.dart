import 'package:firebase_auth/firebase_auth.dart';
import 'package:fynger/data/firebase_service/firebase_auth.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth, Authentication? authentication})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _authentication = authentication ?? Authentication();

  final FirebaseAuth _firebaseAuth;
  final Authentication _authentication;

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  String? get currentUserId => currentUser?.uid;

  Future<void> signIn({required String email, required String password}) {
    return _authentication.Login(email: email, password: password);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String confirmPassword,
    required String username,
    required String bio,
    required dynamic profile,
  }) {
    return _authentication.Signup(
      email: email,
      password: password,
      passwordConfirme: confirmPassword,
      username: username,
      bio: bio,
      profile: profile,
    );
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
