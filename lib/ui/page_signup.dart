// ... all your imports stay the same
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:home_rent/LocalBindings.dart';
import 'package:home_rent/utils/utils.dart';
import 'page_home.dart';
import 'page_login.dart';
import '../widgets/auth_design.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  late String _fname, _lname, _phoneNo, _email, _password, _confirmPassword;

  // ✅ Initialize _role to empty string to avoid late initialization error
  String _role = "";

  late Screen size;

  final List<String> roles = ["Owner", "User"]; // dropdown options
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      form.save();
      return true;
    }
    return false;
  }

  Future<void> _signUp() async {
    if (!validateAndSave()) return;

    if (_password != _confirmPassword) {
      Fluttertoast.showToast(msg: "Passwords do not match!");
      return;
    }

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: _email, password: _password);
      String uid = userCredential.user!.uid;

      await _firestore.collection('users').doc(uid).set({
        'firstName': _fname,
        'lastName': _lname,
        'mobileNo': _phoneNo,
        'email': _email,
        'role': _role, // ✅ saved from dropdown
        'uid': uid,
        'status': true,
        'dateCreated': DateTime.now(),
      });

      Fluttertoast.showToast(msg: "Account Registered Successfully");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SearchPage()),
      );
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(msg: e.message ?? "Error creating account");
    } catch (e) {
      Fluttertoast.showToast(msg: "Unexpected error: $e");
    }
  }

  Widget buildTextField(String hint, IconData icon, Function(String) onSaved,
      {bool obscureText = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(30),
        child: TextFormField(
          cursorColor: Colors.blue[900],
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: (value) =>
              (value == null || value.isEmpty) ? "$hint can't be empty" : null,
          onSaved: (value) => onSaved(value!),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.blue[700]),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
                horizontal: size.wp(2.5), vertical: size.hp(2)),
          ),
        ),
      ),
    );
  }

  Widget buildRoleDropdown() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(30),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.person, color: Colors.blue[700]),
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.symmetric(horizontal: size.wp(2.5), vertical: size.hp(2)),
          ),
          hint: const Text("Role"),
          value: _role.isNotEmpty ? _role : null, // ✅ safe now
          items: roles
              .map((role) => DropdownMenuItem(
                    value: role,
                    child: Text(role),
                  ))
              .toList(),
          onChanged: (val) {
            setState(() {
              _role = val!;
            });
          },
          validator: (val) => val == null || val.isEmpty ? "Please select a role" : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            // Top wave header stays the same
            Stack(
              children: [
                ClipPath(
                  clipper: WaveClipper2(),
                  child: Container(
                    width: double.infinity,
                    height: size.hp(20),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [Color(0x221976d2), Color(0x221976d2)])),
                  ),
                ),
                ClipPath(
                  clipper: WaveClipper3(),
                  child: Container(
                    width: double.infinity,
                    height: size.hp(20),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [Color(0x441976d2), Color(0x441976d2)])),
                  ),
                ),
                ClipPath(
                  clipper: WaveClipper1(),
                  child: Container(
                    width: double.infinity,
                    height: size.hp(20),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [Color(0xff1976d2), Color(0xff1976d2)])),
                    child: Center(
                      child: Text(
                        "Rent Home",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: size.getWidthPx(30)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => SearchPage()),
                      );
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: size.hp(2)),
            buildTextField("First Name", Icons.person, (val) => _fname = val),
            SizedBox(height: size.hp(2)),
            buildTextField("Last Name", Icons.person, (val) => _lname = val),
            SizedBox(height: size.hp(2)),
            buildRoleDropdown(),
            SizedBox(height: size.hp(2)),
            buildTextField("Mobile Number", Icons.phone_android,
                (val) => _phoneNo = "+91$val",
                keyboardType: TextInputType.phone),
            SizedBox(height: size.hp(2)),
            buildTextField("Email", Icons.email, (val) => _email = val,
                keyboardType: TextInputType.emailAddress),
            SizedBox(height: size.hp(2)),
            buildTextField("Password", Icons.lock, (val) => _password = val,
                obscureText: true),
            SizedBox(height: size.hp(2)),
            buildTextField("Confirm Password", Icons.lock,
                (val) => _confirmPassword = val,
                obscureText: true),
            SizedBox(height: size.hp(3)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: ElevatedButton(
                onPressed: _signUp,
                child: Text(
                  "Get Started",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: size.hp(3)),
                ),
              ),
            ),
            SizedBox(height: size.hp(5)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already Registered? ", style: TextStyle(fontSize: size.hp(2))),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const LoginPage()));
                  },
                  child: Text(
                    "Login",
                    style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                        fontSize: size.hp(2),
                        decoration: TextDecoration.underline),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
