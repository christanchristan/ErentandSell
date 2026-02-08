import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/ui/first_screen.dart';
import 'package:home_rent/ui/page_home.dart';
import 'package:home_rent/ui/page_onboarding.dart';
import 'package:home_rent/utils/utils.dart';
import '../LocalBindings.dart';
import 'page_search.dart'; // make sure you have SearchPage imported

class SplashScreen extends StatefulWidget {
  final bool freeTrialEnabled; // ✅ Add this

  const SplashScreen({super.key, required this.freeTrialEnabled}); // ✅ Update constructor
 

  @override
  _SplashScreenState createState() => _SplashScreenState();
}


class _SplashScreenState extends State<SplashScreen> {
  late Screen size;



  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), () {
      navigateFromSplash();
    });
  }

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    // Set status bar and navigation bar color
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xfff8f5f0),
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xfff8f5f0),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      body: SizedBox.expand(
        child: Container(
          color: const Color(0xfff8f5f0),
          child: Center(
            child: Image.asset(
              'assets/city.gif',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Updated navigation logic
  Future<void> navigateFromSplash() async {
    final String? isOnBoard =
        await LocalStorage.sharedInstance.loadAuthStatus(Constants.isOnBoard);
    final String? isLoggedIn =
        await LocalStorage.sharedInstance.loadAuthStatus(Constants.isLoggedIn);

    // 1️⃣ First-time user → Onboarding
    if (isOnBoard == null || isOnBoard == "0") {
      await LocalStorage.sharedInstance.setAuthStatus(
        key: Constants.isOnBoard,
        value: "1",
      );
      await LocalStorage.sharedInstance.setAuthStatus(
        key: Constants.isLoggedIn,
        value: "false",
      );
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => OnBoardingPage(freeTrialEnabled: widget.freeTrialEnabled), // ✅ pass it
  ),
);

      return;
    }

    // 2️⃣ Onboarded but not logged in → FirstScreen
    if (isLoggedIn == null || isLoggedIn == "false") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => FirstScreen()),
      );
      return;
    }

    // 3️⃣ Onboarded and logged in → SearchPage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SearchPage()),
    );
  }
}
