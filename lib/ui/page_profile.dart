import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:home_rent/utils/utils.dart';

// Colors
const Color colorCurve = Color(0xFF42A5F5);
const Color backgroundColor = Colors.white;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Screen size;
  Map<String, dynamic>? userData;
  bool _isLoading = true;
  bool _uploadingImage = false;

  final TextEditingController _currentPasswordCtrl =
      TextEditingController();
  final TextEditingController _newPasswordCtrl =
      TextEditingController();

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchUserFromFirestore();
  }

  @override
  void dispose() {
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  // ================= FETCH USER =================
  Future<void> fetchUserFromFirestore() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        setState(() {
          userData = doc.data();
          _isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error loading profile");
      setState(() => _isLoading = false);
    }
  }

  // ================= UPLOAD PROFILE PHOTO =================
  Future<void> _pickAndUploadPhoto() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final XFile? image =
          await _picker.pickImage(source: ImageSource.gallery);

      if (image == null) return;

      setState(() => _uploadingImage = true);

      final file = File(image.path);
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_photos')
          .child('${user.uid}.jpg');

      await ref.putFile(file);

      final downloadUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'photoURL': downloadUrl});

      setState(() {
        userData!['photoURL'] = downloadUrl;
        _uploadingImage = false;
      });

      Fluttertoast.showToast(msg: "Profile photo updated");
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to upload image");
      setState(() => _uploadingImage = false);
    }
  }

  // ================= CHANGE PASSWORD =================
  Future<void> _changePassword() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) return;

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: _currentPasswordCtrl.text.trim(),
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(_newPasswordCtrl.text.trim());

      Navigator.pop(context);
      Fluttertoast.showToast(msg: "Password updated");
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(msg: e.message ?? "Error");
    }
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Change Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: "Current Password"),
            ),
            TextField(
              controller: _newPasswordCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: "New Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: _changePassword,
              child: const Text("Update")),
        ],
      ),
    );
  }

  // ================= TIMESTAMP =================
  String formatTimestamp(Timestamp? t) {
    if (t == null) return '—';
    final d = t.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: colorCurve,
        title: const Text('User Profile'),
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 720,
            child: Stack(
              children: [
                // ================= COVER =================
                FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: 0.35,
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: userData!['photoURL'] != null &&
                                userData!['photoURL'] != ''
                            ? NetworkImage(userData!['photoURL'])
                            : const AssetImage('assets/icons/avatar.png')
                                as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // ================= CARD =================
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 180, 16, 16),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(top: 40),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 40),
                            _infoRow(Icons.phone, "Phone",
                                userData!['mobileNo'] ?? ''),
                            _infoRow(Icons.email, "Email",
                                userData!['email'] ?? ''),
                            _infoRow(Icons.badge, "Role",
                                userData!['role'] ?? ''),
                            _infoRow(
                                Icons.calendar_today,
                                "Created",
                                formatTimestamp(
                                    userData!['dateCreated'])),

                            const SizedBox(height: 20),

                            Center(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.lock),
                                label:
                                    const Text("Change Password"),
                                onPressed:
                                    _showChangePasswordDialog,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ================= AVATAR =================
                      Positioned(
                        left: 16,
                        child: GestureDetector(
                          onTap: _pickAndUploadPhoto,
                          child: Stack(
                            children: [
                              Container(
                                height: 80,
                                width: 80,
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  image: DecorationImage(
                                    image: userData!['photoURL'] !=
                                                null &&
                                            userData!['photoURL'] !=
                                                ''
                                        ? NetworkImage(
                                            userData!['photoURL'])
                                        : const AssetImage(
                                                'assets/icons/avatar.png')
                                            as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              if (_uploadingImage)
                                const Positioned.fill(
                                  child: ColoredBox(
                                    color: Colors.black45,
                                    child: Center(
                                      child:
                                          CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              const Positioned(
                                bottom: 4,
                                right: 4,
                                child: Icon(Icons.camera_alt,
                                    color: Colors.white),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 8),
            Text(label,
                style:
                    const TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16)),
        const Divider(),
      ],
    );
  }
}
