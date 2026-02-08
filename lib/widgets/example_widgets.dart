import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:home_rent/LocalBindings.dart';
import 'package:home_rent/ui/about_developers.dart';
import 'package:home_rent/ui/first_screen.dart';
import 'package:home_rent/ui/page_add_house.dart';
import 'package:home_rent/ui/page_custom_search.dart';
import 'package:home_rent/services/network_image.dart';
import 'package:home_rent/ui/page_login.dart';
import 'package:home_rent/ui/page_profile.dart';
import 'package:home_rent/ui/page_splash.dart';
import 'package:home_rent/ui/page_users.dart';
import 'package:home_rent/utils/utils.dart';
import 'package:home_rent/utils/utils.dart' as util; // ⚡ use prefix
import 'package:home_rent/utils/responsive_screen.dart';

// ---------------- DRAWER ----------------
Widget drawer(img, context, imageUrl, name, email, logStatus, docRef) {
  Screen size = Screen(MediaQuery.of(context).size);

  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        DrawerHeader(
          decoration: BoxDecoration(
            color: util.colorCurve, // use prefixed import
          ),
          child: Stack(
            children: <Widget>[
              SizedBox(height: size.hp(100)),
              Positioned(
                right: 5,
                top: 0,
                child: logStatus == "true" && imageUrl != null
                    ? userProfile(imageUrl, true)
                    : userProfile(imageUrl, false),
              ),
              Positioned(
                left: 5,
                bottom: 27,
                child: Text(
                  name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 25),
                ),
              ),
              Positioned(
                left: 5,
                bottom: 10,
                child: Text(
                  email,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w300,
                      fontSize: 17),
                ),
              ),
            ],
          ),
        ),

        // Search Property
        ListTile(
          leading: Icon(
            FontAwesomeIcons.searchLocation,
            color: Colors.deepOrangeAccent,
            size: 20,
          ),
          title: const Text(
            "Search Property",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => CustomSearchPage()));
          },
        ),

        // Post Ad
        ListTile(
          leading: Icon(
            FontAwesomeIcons.home,
            size: 20,
            color: Colors.blue[700],
          ),
          title: const Text(
            "Post Your Rental Home",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: () {
            Navigator.pop(context);
            if (logStatus == "false") {
              Fluttertoast.showToast(msg: 'Login / Signup is required');
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => FirstScreen()));
            } else {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AddHouse(docRef: docRef)));
            }
          },
        ),

        // My Favourites
    ListTile(
  leading: const Icon(
    FontAwesomeIcons.solidHeart,
    size: 20,
    color: Colors.red,
  ),
  title: const Text(
    "My Favourites",
    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
  ),
  onTap: () {
    Navigator.pop(context); // Close the drawer or current screen
    if (logStatus == "false") {
      Fluttertoast.showToast(msg: 'Login / Signup is required');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => FirstScreen()));
    } else {
      Fluttertoast.showToast(msg: 'Redirected to Favourites Page');
      // Navigate to your Favorites page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FavouritePage()),
      );
    }
  },
),



        // Pay Rents
        ListTile(
          leading: const Icon(
            FontAwesomeIcons.wallet,
            size: 20,
            color: Colors.green,
          ),
          title: const Text(
            'Pay Your Rents',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: () {
            Navigator.pop(context);
            if (logStatus == "false") {
              Fluttertoast.showToast(msg: 'Login / Signup is required');
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => FirstScreen()));
            } else {
              Navigator.push(
                  context, MaterialPageRoute(builder: (_) => Users()));
            }
          },
        ),

        // Contact Users
        ListTile(
          leading: const Icon(
            FontAwesomeIcons.users,
            size: 20,
            color: Colors.deepPurpleAccent,
          ),
          title: const Text(
            'Contact Users',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: () {
            Navigator.pop(context);
            if (logStatus == "false") {
              Fluttertoast.showToast(msg: 'Login / Signup is required');
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => FirstScreen()));
            } else {
              Navigator.push(
                  context, MaterialPageRoute(builder: (_) => Users()));
            }
          },
        ),

        const Divider(color: Colors.black26),

        // Profile
        if (logStatus == "true")
          ListTile(
            leading: const Icon(
              FontAwesomeIcons.userAlt,
              size: 20,
              color: Colors.grey,
            ),
            title: const Text(
              'Manage Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
            ),
            onTap: () {
              Navigator.pop(context);
             Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => const ProfilePage(),
  ),
);
            },
          ),

        // About Developers
        ListTile(
          leading: const Icon(
            FontAwesomeIcons.code,
            size: 20,
            color: Colors.grey,
          ),
          title: const Text(
            'About Developers',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => AboutDevelopers()));
          },
        ),
        // Log In / Log Out




        
        ListTile(
          leading: Icon(
            logStatus == "true"
                ? FontAwesomeIcons.signOutAlt
                : FontAwesomeIcons.signInAlt,
            size: 20,
            color: Colors.grey,
          ),
          title: Text(
            logStatus == "true" ? 'Log-Out' : 'Log-In',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          ),
          onTap: logStatus == "true"
              ? () async {
                    try {
        LocalStorage.sharedInstance
            .setAuthStatus(key: Constants.isLoggedIn, value: "false");
        LocalStorage.sharedInstance
            .setUserRef(key: Constants.userRef, value: "NULL");
        Fluttertoast.showToast(msg: 'Logged Out Successfully');
      } catch (e) {
        print(e);
      }
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(
    builder: (_) => SplashScreen(freeTrialEnabled: true), // ✅ pass a value
  ),
);
                     
                }
              : () {
                  Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (_) => LoginPage()));
                },
        ),
      ],


      
    ),
  );
}

// ---------------- USER PROFILE WIDGET ----------------
Widget userProfile(imagePath, val) {
  return Container(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(43),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: val
              ? PNetworkImage(imagePath, height: 70, width: 70)
              : Image.asset('assets/icons/avatar.png', height: 70, width: 70),
        ),
      ),
    ),
  );
}
