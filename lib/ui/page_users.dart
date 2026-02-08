import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:home_rent/ui/page_payment.dart';
import 'package:home_rent/utils/responsive_screen.dart';
import 'package:home_rent/model/local_user.dart';
import 'package:home_rent/model/house.dart'; // HouseFormData

class Users extends StatefulWidget {
  const Users({super.key});

  @override
  State<Users> createState() => _UsersState();
}

class _UsersState extends State<Users> {
  late Screen size;
  String searchQuery = "";

  /// 🔹 LOCAL USERS LIST (replace later with SharedPreferences if needed)
  final List<LocalUser> users = [
    LocalUser(
      firstName: 'Rahul',
      lastName: 'Sharma',
      city: 'Delhi',
      mobileNo: '+911234567890',
      email: 'rahul@gmail.com',
    ),
    LocalUser(
      firstName: 'Anita',
      lastName: 'Verma',
      city: 'Mumbai',
      mobileNo: '+919876543210',
      email: 'anita@gmail.com',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    final filteredUsers = users.where((user) {
      final name = '${user.firstName} ${user.lastName}'.toLowerCase();
      return name.contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(
            hintText: "Search People",
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (value) {
            setState(() {
              searchQuery = value.toLowerCase();
            });
          },
        ),
        backgroundColor: Colors.blue[700],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(size.getWidthPx(10)),
        itemCount: filteredUsers.length,
        itemBuilder: (context, index) {
          return getUserCard(filteredUsers[index]);
        },
      ),
    );
  }

 Widget getUserCard(LocalUser user) {
  return Container(
    margin: EdgeInsets.only(bottom: size.getWidthPx(10)),
    child: Card(
      elevation: 4,
      child: SizedBox(
        height: size.hp(15),
        child: Row(
          children: [
            // Profile Image
            Container(
              width: size.hp(15),
              color: Colors.grey,
              child: user.profileImage.isNotEmpty
                  ? Image.network(user.profileImage, fit: BoxFit.cover)
                  : Image.asset('assets/icons/avatar.png'),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: size.getWidthPx(12),
                  horizontal: size.getWidthPx(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      "${user.firstName} ${user.lastName}",
                      style: TextStyle(
                        fontSize: size.getWidthPx(20),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // City
                    Row(
                      children: [
                        const Icon(FontAwesomeIcons.mapMarkerAlt,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text("${user.city}, India"),
                      ],
                    ),
                    const Spacer(),
                    // Action Buttons
                    Row(
                      children: [
                        _iconButton(
                          icon: FontAwesomeIcons.phoneAlt,
                          color: Colors.green,
                          onPressed: () => _launch("tel:${user.mobileNo}"),
                        ),
                        SizedBox(width: size.getWidthPx(12)),
                        _iconButton(
                          icon: FontAwesomeIcons.solidComment,
                          color: Colors.red,
                          onPressed: () => _launch("sms:${user.mobileNo}"),
                        ),
                        SizedBox(width: size.getWidthPx(12)),
                   
                   
                      _iconButton(
  icon: FontAwesomeIcons.wallet,
  color: Colors.blue,
  onPressed: () async {
    try {
      // 🔹 Replace with the actual Firestore house ID
      String houseId = "qbi7K3WFEFVX0zC9gfNNjpT0eMj1";

      // 🔹 Fetch house from Firestore
      DocumentSnapshot houseDoc = await FirebaseFirestore
          .instance
          .collection('houses')
          .doc(houseId)
          .get();

      if (!houseDoc.exists) {
        Fluttertoast.showToast(msg: "House not found");
        return;
      }

      final houseData = houseDoc.data() as Map<String, dynamic>;
      HouseFormData house = HouseFormData.fromMap(houseData);

      // 🔹 Fetch owner info
      DocumentSnapshot ownerDoc = await FirebaseFirestore
          .instance
          .collection('users')
          .doc(house.ownerId)
          .get();

      if (!ownerDoc.exists) {
        Fluttertoast.showToast(msg: "Owner not found");
        return;
      }

      final ownerData = ownerDoc.data() as Map<String, dynamic>;

      // 🔹 Get current logged-in user from Firebase Auth
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        Fluttertoast.showToast(msg: "You must be logged in to pay");
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentPage(
            house: house,
            ownerFirstName: ownerData['firstName'] ?? 'Owner',
            ownerLastName: ownerData['lastName'] ?? '',
            ownerEmail: ownerData['email'] ?? '',
            ownerMobileNo: ownerData['mobileNo'] ?? '',
            currentUserId: firebaseUser.uid,
            currentUserEmail: firebaseUser.email,
            currentUserName: firebaseUser.displayName,
            currentPhone: firebaseUser.phoneNumber,
          ),
        ),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  },
),

                     
                     
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _iconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: size.getWidthPx(40),
      height: size.getWidthPx(40),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 18),
        onPressed: onPressed,
      ),
    );
  }

  Future<void> _launch(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      Fluttertoast.showToast(msg: "Cannot open $url");
    }
  }

  // 🔹 Helper method to fetch a house from Firestore
  Future<HouseFormData?> fetchHouseFromFirebase(String houseId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('houses')
          .doc(houseId)
          .get();

      if (!doc.exists) return null;

      return HouseFormData.fromMap(doc.data()!, docId: doc.id);
    } catch (e) {
      print("Error fetching house: $e");
      return null;
    }
  }
}
