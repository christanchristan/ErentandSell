import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/ui/page_splash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

 

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Needed for async initialization

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
   await checkFreeTrial();
  

  // Activate App Check (debug mode for testing)
await FirebaseAppCheck.instance.activate(
  androidProvider: AndroidProvider.debug,
  appleProvider: AppleProvider.debug,
  webProvider: ReCaptchaV3Provider('YOUR_RECAPTCHA_SITE_KEY'),
);


  // Lock portrait orientation
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Set status bar and navigation bar colors
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: const Color(0xfff8f5f0), // Status bar background
    statusBarIconBrightness: Brightness.dark, // Status bar icons
    systemNavigationBarColor: Colors.white, // Navigation bar background
    systemNavigationBarIconBrightness: Brightness.dark, // Navigation bar icons
  ));









 
  // Fetch Remote Config to check free trial
  bool freeTrialEnabled = await fetchFreeTrialConfig();


  runApp(MyApp(freeTrialEnabled: freeTrialEnabled));


}




Future<void> checkFreeTrial() async {
  try {
    final remoteConfig = FirebaseRemoteConfig.instance;

    // Set default value
    await remoteConfig.setDefaults(<String, dynamic>{
      'isFreeTrialEnabled': true,
    });

    // Fetch latest values from Firebase
    await remoteConfig.fetchAndActivate();

    // Get the value
    bool freeTrialEnabled = remoteConfig.getBool('isFreeTrialEnabled');

    if (freeTrialEnabled) {
      print('✅ Free trial is enabled!');
    } else {
      print('❌ Free trial is disabled!');
    }
  } catch (e) {
    print('Error fetching Remote Config: $e');
  }
}

// Function to fetch free trial value from Remote Config
Future<bool> fetchFreeTrialConfig() async {
  try {
    final remoteConfig = FirebaseRemoteConfig.instance;

    // Set default values
    await remoteConfig.setDefaults(<String, dynamic>{
      'isFreeTrialEnabled': true, // default to true
    });

    // Fetch latest values from Firebase
    await remoteConfig.fetchAndActivate();

    // Return the value
    return remoteConfig.getBool('isFreeTrialEnabled');
  } catch (e) {
    print('Remote Config fetch failed: $e');
    return true; // default to free trial if fetch fails
  }
}

class MyApp extends StatelessWidget {
  final bool freeTrialEnabled;


  const MyApp({super.key, required this.freeTrialEnabled});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ET-Rent',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SplashScreen(freeTrialEnabled: freeTrialEnabled),
    );
  }
}   
