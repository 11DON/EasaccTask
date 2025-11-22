import 'package:flutter/material.dart';
import 'package:isaacc_task/components/logo.dart';
import 'package:isaacc_task/components/myButton.dart';
import 'package:isaacc_task/pages/settingsPage.dart';
import 'package:isaacc_task/services/facebook_auth.dart';
import 'package:isaacc_task/services/google_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //
  //
  // Auth services and variables
  //
  //
  final GoogleAuthService authService = GoogleAuthService();
  final FacebookAuthService facebookAuth = FacebookAuthService();
  String? googleEmail;
  String? facebookName;
  @override
  Widget build(BuildContext context) {
    // MediaQuery for responsive sizing
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Login Page')),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //
                //
                // LOGO
                //
                //
                Logo(),
                SizedBox(height: screenHeight * 0.05),
                Text(
                  'Welcome to Easacc',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: screenWidth * 0.09,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.08),
                //
                //
                // Google Sign In Button
                //
                //
                MyButton(
                  label: "Login with Google",
                  icon: (Icons.g_mobiledata_outlined),
                  onPressed: () async {
                    final userCredential = await authService.signInWithGoogle();
                    if (userCredential != null) {
                      setState(() {
                        googleEmail = userCredential.user?.email;
                      });
                      print(
                        'Google login successful: ${userCredential.user?.email}',
                      );
                    } else {
                      print('Google login failed');
                    }
                  },
                ),
                //
                //
                // Email logged IN
                //
                //
                if (googleEmail != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      "$googleEmail",
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),

                //
                //
                // Google Sign Out Button
                //
                //
                SizedBox(height: screenHeight * 0.01),
                Container(
                  width: screenWidth * 0.5,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: () async {
                        setState(() {
                          googleEmail = '';
                        });
                        await authService.signOut();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Logged Out from Google"),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Center(
                        child: Text(
                          "Google sign Out",
                          style: TextStyle(color: Colors.blue, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                //
                //
                // Facebook Sign In Button
                //
                //
                MyButton(
                  label: "Login with Facebook",
                  icon: (Icons.facebook),
                  onPressed: () async {
                    final userData = await facebookAuth.signInWithFacebook();
                    if (userData != null) {
                      setState(() {
                        facebookName = userData['name'];
                      });
                      // Successful login
                      print("Facebook login successful: ${userData['name']}");
                    } else {
                      print("Login Failed");
                    }
                  },
                ),
                //
                //
                // Facebook Account Logged IN
                //
                //
                if (facebookName != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      "$facebookName",
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                //
                //
                // Facebook Sign Out Button
                //
                //
                SizedBox(height: screenHeight * 0.01),
                Container(
                  width: screenWidth * 0.5,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: () async {
                        await facebookAuth.signOut();
                        setState(() {
                          facebookName = '';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Logged Out from facebook"),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Center(
                        child: Text(
                          "Facebook sign Out",
                          style: TextStyle(color: Colors.blue, fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                MyButton(
                  label: "Go to Settings",
                  icon: Icons.settings,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Settingspage()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
