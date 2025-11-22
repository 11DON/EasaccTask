import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookAuthService {
  //// Sign in with Facebook and fetch user data
  Future<Map<String, dynamic>?> signInWithFacebook() async {
    try {
      // Login with email and profile
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );
      // init user data with login info
      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(
          fields: "email,name,picture.width(200)",
        );
        return userData;
      } else {
        print("Facebook login failed: ${result.status}");
        return null;
      }
    } catch (e) {
      print("Error during Facebook login: $e");
      return null;
    }
  }

  /// Logout
  Future<void> signOut() async {
    await FacebookAuth.instance.logOut();
  }

  /// Check if user is already logged in
  Future<Map<String, dynamic>?> getUserData() async {
    final accessToken = await FacebookAuth.instance.accessToken;
    if (accessToken != null) {
      final userData = await FacebookAuth.instance.getUserData(
        fields: "name,email,picture.width(200)",
      );
      return userData;
    }
    return null;
  }
}
