import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:home_rent/ui/about_developers.dart';
import 'package:home_rent/ui/first_screen.dart';
import 'package:home_rent/ui/page_add_house.dart';
import 'package:home_rent/ui/page_home.dart';
import 'package:home_rent/ui/page_settings.dart';
import 'package:home_rent/utils/utils.dart' as utils;
import 'package:home_rent/ui/page_custom_search.dart';
import 'package:home_rent/ui/page_login.dart';
import 'package:home_rent/ui/page_profile.dart';
import 'package:home_rent/ui/page_users.dart';
import 'package:home_rent/services/network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:home_rent/ui/page_contact_us.dart';
import 'package:home_rent/ui/favourite_page.dart';
import 'package:home_rent/ui/terms_and_conditions_page.dart';
import 'package:in_app_review/in_app_review.dart';

Widget drawer(
    dynamic img,
    BuildContext context,
    String? imageUrl,
    String name,
    String email,
    String? userRef) {
  final user = FirebaseAuth.instance.currentUser;
  bool loggedIn = user != null;
  String uid = user?.uid ?? '';

  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        // Drawer Header with gradient
        DrawerHeader(
          child: Stack(
            children: [
              Positioned(
                right: 5,
                top: 0,
                child: userProfile(imageUrl, loggedIn && imageUrl != null),
              ),
              Positioned(
                left: 5,
                bottom: 27,
                child: Text(
                  loggedIn ? user.displayName ?? name : name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                  ),
                ),
              ),
              Positioned(
                left: 5,
                bottom: 10,
                child: Text(
                  loggedIn ? user.email ?? email : email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF6A11CB), // Purple
                const Color(0xFF2575FC), // Blue
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.only(
              bottomRight: Radius.circular(32),
              bottomLeft: Radius.circular(32),
            ),
          ),
        ),

        // Search Property
        ListTile(
          title: const Text("Search Property"),
          leading: const Icon(FontAwesomeIcons.searchLocation),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CustomSearchPage()),
            );
          },
        ),

        // Post Ad
        ListTile(
          title: const Text("Post Your Rental Properties"),
          leading: const Icon(FontAwesomeIcons.home),
          onTap: () {
            Navigator.pop(context);
            if (!loggedIn) {
              Fluttertoast.showToast(msg: 'Login / Signup is required');
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => LoginPage()));
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddHouse(docRef: uid),
                ),
              );
            }
          },
        ),

        // My Favourites
        if (loggedIn)
          ListTile(
            leading: const Icon(
              FontAwesomeIcons.solidHeart,
              size: 20,
            ),
            title: const Text("My Favourites"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavouritePage(userId: uid),
                ),
              );
            },
          ),

        // Terms & Conditions
        ListTile(
          title: const Text("Terms and Conditions"),
          leading: const Icon(FontAwesomeIcons.fileContract),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsAndConditionsPage()),
            );
          },
        ),

        // About Developers
        ListTile(
          title: const Text("About Us"),
          leading: const Icon(FontAwesomeIcons.code),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AboutDevelopers()),
            );
          },
        ),

        // Rate Us
        ListTile(
          title: const Text("Rate Us"),
          leading: const Icon(FontAwesomeIcons.star),
          onTap: () async {
            Navigator.pop(context);
            final InAppReview inAppReview = InAppReview.instance;
            if (await inAppReview.isAvailable()) {
              await inAppReview.requestReview();
            } else {
              Fluttertoast.showToast(
                  msg: "In-app review not available. Redirecting to store.");
            }
          },
        ),

        // Log In / Log Out
        ListTile(
          title: Text(loggedIn ? 'Log-Out' : 'Log-In'),
          leading: Icon(
            loggedIn ? FontAwesomeIcons.signOutAlt : FontAwesomeIcons.signInAlt,
          ),
          onTap: () async {
            if (loggedIn) {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => SearchPage()));
            } else {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => LoginPage()));
            }
          },
        ),
      ],
    ),
  );
}

// User profile circle with white border
Widget userProfile(String? imagePath, bool hasImage) {
  return Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(43)),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(4),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(35)),
          child: hasImage
              ? PNetworkImage(
                  imagePath!,
                  height: 70,
                  width: 70,
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  'assets/icons/avatar.png',
                  height: 70,
                  width: 70,
                  fit: BoxFit.cover,
                ),
        ),
      ),
    ),
  );
}
