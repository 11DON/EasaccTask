import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  /// Function For Signing in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Initialize on Android or ios with serverClientId
      if (!kIsWeb) {
        await _googleSignIn.initialize(
          serverClientId:
              '765664406964-gpj9cqm78oo3ptdugnj8ngp4batmg87s.apps.googleusercontent.com',
        );
      }

      // On Web, Android, iOS use authenticate()
      final googleUser = await _googleSignIn.authenticate();

      // Get authentication tokens
      final googleAuth = await googleUser.authentication;

      // Create Firebase credential using Google ID token
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // create firebase crendetial from google id token
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      print('Error during Google sign-in: $e');
      return null;
    }
  }

  /// Sign out from Google and Firebase
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
