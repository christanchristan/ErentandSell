import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:home_rent/utils/utils.dart';
import 'page_forgotpass.dart';
import 'page_home.dart';
import 'page_signup.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? _ownerPhone;
  late Screen size;
  bool _isLoading = false;
  String? _email;
  String? _password;
  bool passwordVisible = true;

  final _formKey = GlobalKey<FormState>();

  void _togglePasswordVisibility() {
    setState(() {
      passwordVisible = !passwordVisible;
    });
  }

  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      form.save();
      return true;
    }
    return false;
  }

  Future<void> validateAndSubmit() async {
    FocusScope.of(context).unfocus();
    if (!validateAndSave()) return;

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email!.trim(),
        password: _password!.trim(),
      );

      Fluttertoast.showToast(msg: "Login successful");
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SearchPage()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }






Future<void> _signInWithGoogle() async {
  setState(() => _isLoading = true);

  try {
    final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      Fluttertoast.showToast(msg: "Google sign-in cancelled");
      return;
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
    final user = userCredential.user;

    if (user != null) {
      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      String role;

      if (userDoc.exists && userDoc.data()!['role'] != null) {
        // ✅ User exists, read existing role
        role = userDoc.data()!['role'];
      } else {
        // ✅ New user: ask for role
        String? selectedRole = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Select your role'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, 'User'),
                  child: const Text('User'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, 'Owner'),
                  child: const Text('Owner'),
                ),
              ],
            ),
          ),
        );

        // Default to User
        role = selectedRole ?? 'User';


        // Save new user to Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'firstName': user.displayName?.split(' ').first ?? '',
          'lastName': user.displayName?.split(' ').last ?? '',
          'email': user.email ?? '',
          'photoURL': user.photoURL ?? '',
          'role': role,
          'status': true,
          'mobileNo': role == 'Owner' ?  '' : '',
          'dateCreated': FieldValue.serverTimestamp(),
          'lastLogin': DateTime.now(),
        }, SetOptions(merge: true));
      }

      Fluttertoast.showToast(msg: "Login successful as $role");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SearchPage()),
      );
    }
  } catch (e) {
    Fluttertoast.showToast(msg: "Google sign-in failed: $e");
  } finally {
    setState(() => _isLoading = false);
  }
}


Future<String?> verifyOwnerPhoneNumber() async {
  String? phoneNumber;

  TextEditingController phoneController = TextEditingController();

  // Outer dialog to ask for phone number
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Enter your phone number'),
      content: TextField(
        controller: phoneController,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(hintText: '+251900000000'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            String inputPhone = phoneController.text.trim();
            if (inputPhone.isEmpty) return;

            // Start Firebase phone verification
            await FirebaseAuth.instance.verifyPhoneNumber(
              phoneNumber: inputPhone,
              verificationCompleted: (PhoneAuthCredential credential) async {
                // Auto verification (rare on web)
                await FirebaseAuth.instance.signInWithCredential(credential);
                phoneNumber = inputPhone;
                Navigator.pop(context); // close outer dialog
              },
              verificationFailed: (FirebaseAuthException e) {
                Fluttertoast.showToast(
                    msg: 'Phone verification failed: ${e.message}');
              },
              codeSent: (String verificationId, int? resendToken) async {
                // Declare smsCode here
                String? smsCodeInput;

                // Inner dialog to ask for SMS code
                String? smsCode = await showDialog<String>(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => AlertDialog(
                    title: const Text('Enter SMS code'),
                    content: TextField(
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(hintText: '123456'),
                      onChanged: (val) => smsCodeInput = val,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, null),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, smsCodeInput),
                        child: const Text('Verify'),
                      ),
                    ],
                  ),
                );

                if (smsCode != null && smsCode.isNotEmpty) {
                  // Sign in with the entered SMS code
                  PhoneAuthCredential credential =
                      PhoneAuthProvider.credential(
                          verificationId: verificationId, smsCode: smsCode);
                  await FirebaseAuth.instance.signInWithCredential(credential);
                  phoneNumber = inputPhone;
                  Navigator.pop(context); // close outer dialog
                } else {
                  Fluttertoast.showToast(msg: "SMS code is empty");
                }
              },
              codeAutoRetrievalTimeout: (String verificationId) {},
            );
          },
          child: const Text('Send Code'),
        ),
      ],
    ),
  );

  return phoneNumber;
}
  



  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.blue[700],
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => SearchPage()),
            );
          },
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            // HEADER
            Container(
              height: size.hp(37),
              width: double.infinity,
              color: Colors.blue[700],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/logo_inverted_transperant.png',
                    width: size.wp(30),
                    height: size.wp(30),
                  ),
                  SizedBox(height: size.hp(1)),
                  Text(
                    "Rent Home",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: size.hp(4),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: size.hp(2)),

            // EMAIL
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(30),
                child: TextFormField(
                  cursorColor: Colors.blue[900],
                  decoration: InputDecoration(
                    hintText: "Email",
                    prefixIcon: Icon(Icons.email, color: Colors.blue[700]),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: size.wp(2.5),
                      vertical: size.hp(2),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? "Email can't be empty" : null,
                  onSaved: (v) => _email = v,
                ),
              ),
            ),

            SizedBox(height: size.hp(2)),

            // PASSWORD
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(30),
                child: TextFormField(
                  onSaved: (v) => _password = v,
                  obscureText: passwordVisible,
                  cursorColor: Colors.blue[800],
                  decoration: InputDecoration(
                    hintText: "Password",
                    prefixIcon: Icon(Icons.lock, color: Colors.blue[700]),
                    suffixIcon: IconButton(
                      icon: Icon(
                        passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: _togglePasswordVisibility,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: size.wp(2.5),
                      vertical: size.hp(2),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? "Password can't be empty" : null,
                ),
              ),
            ),

            SizedBox(height: size.hp(3)),

            // LOGIN BUTTON
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1976d2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: size.wp(6),
                    vertical: size.hp(2),
                  ),
                ),
                onPressed: validateAndSubmit,
                child: Text(
                  "Login",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: size.hp(3),
                  ),
                ),
              ),
            ),

            SizedBox(height: size.hp(2)),

            // GOOGLE SIGN-IN
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.login),
                label: const Text("Sign in with Google"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                onPressed: _signInWithGoogle,
              ),
            ),

            SizedBox(height: size.hp(2)),

            // SIGN UP
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? "),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpPage(),
                      ),
                    );
                  },
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
