import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

import '../../models/user_model.dart';

@LazySingleton()
class AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<UserModel> signInWithEmail(String email, String password) async {
    final result = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _userToModel(result.user!);
  }

  Future<UserModel> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign in cancelled');
    }
    final auth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final result = await _firebaseAuth.signInWithCredential(credential);
    return _userToModel(result.user!);
  }

  Future<UserModel> registerWithEmail(
    String email,
    String password,
    String nombre,
  ) async {
    final result = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.updateDisplayName(nombre);
    return _userToModel(result.user!);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }

  UserModel? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return _userToModel(user);
  }

  Stream<UserModel?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;
      return _userToModel(user);
    });
  }

  Future<void> updateProfileInAuth(String nombre, String? fotoUrl) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;
    if (user.displayName != nombre) await user.updateDisplayName(nombre);
    if (user.photoURL != fotoUrl) await user.updatePhotoURL(fotoUrl);
  }

  UserModel _userToModel(User user) {
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      nombre: user.displayName ?? user.email?.split('@').first ?? '',
      fotoUrl: user.photoURL,
    );
  }
}
