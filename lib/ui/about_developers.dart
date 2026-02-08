import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/utils/responsive_screen.dart';

class AboutDevelopers extends StatelessWidget {
  late Screen size;

  AboutDevelopers({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.blue[700],
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    size = Screen(MediaQuery.of(context).size);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(FontAwesomeIcons.code, size: size.getWidthPx(18)),
            SizedBox(width: size.getWidthPx(10)),
            const Text(
              'About Us',
              style: TextStyle(fontFamily: 'Ex02'),
            ),
          ],
        ),
        backgroundColor: Colors.blue[700],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: size.getWidthPx(15)),
              getDevCard(
                context,
                websiteUrl: 'https://waliadigitalsolution.com',
                facebookUrl: 'https://www.facebook.com/people/Walia-Digital/61570504048103',
                instagramUrl: 'https://www.instagram.com/walia_digital_solutions',
                telegramUrl: 'https://t.me/waliadigital', // Add your Telegram
                tiktokUrl: 'https://www.tiktok.com/@walia_digital_solution', // Add your TikTok
                name: 'Walia Digital Solution',  
                role: 'Digital & Creative Services Provider\n\nVISIT US',
                imagePath: 'assets/developers/Capture.jpg',
              ),
              SizedBox(height: size.getWidthPx(20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget getDevCard(
    BuildContext context, {
    required String websiteUrl,
    required String facebookUrl,
    required String instagramUrl,
    required String telegramUrl,
    required String tiktokUrl,
    required String name,
    required String role,
    required String imagePath,
  }) {
    return SizedBox(
      width: size.wp(72),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(size.getWidthPx(10)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ===== IMAGE + WAVES =====
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                ClipPath(
                  clipper: WaveClipperTwo(),
                  child: Container(
                    height: size.hp(18),
                    color: Colors.blue[700]!.withOpacity(0.9),
                  ),
                ),
                ClipPath(
                  clipper: WaveClipperOne(),
                  child: Container(
                    height: size.hp(19),
                    color: Colors.blue[700]!.withOpacity(0.3),
                  ),
                ),
                Positioned(
                  bottom: -size.getWidthPx(50),
                  child: CircleAvatar(
                    radius: size.getWidthPx(60),
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: size.getWidthPx(55),
                      backgroundImage: AssetImage(imagePath),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: size.getWidthPx(60)),

            // ===== NAME =====
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size.getWidthPx(20),
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: size.getWidthPx(8)),

            // ===== DESCRIPTION =====
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.wp(6)),
              child: Text(
                role,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: size.getWidthPx(15),
                  color: Colors.grey[700],
                ),
              ),
            ),

            SizedBox(height: size.getWidthPx(16)),

            // ===== SOCIAL LINKS =====
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _socialButton(FontAwesomeIcons.globe, websiteUrl),
                _socialButton(FontAwesomeIcons.facebook, facebookUrl),
                _socialButton(FontAwesomeIcons.instagram, instagramUrl),
                _socialButton(FontAwesomeIcons.telegram, telegramUrl),
                _socialButton(FontAwesomeIcons.tiktok, tiktokUrl),
              ],
            ),

            SizedBox(height: size.getWidthPx(16)),
          ],
        ),
      ),
    );
  }

  Widget _socialButton(IconData icon, String url) {
    return IconButton(
      icon: Icon(icon, size: 22),
      onPressed: () async {
        final uri = Uri.parse(url);
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          Fluttertoast.showToast(
            msg: "Cannot open link",
            backgroundColor: Colors.black,
            textColor: Colors.white,
          );
        }
      },
    );
  }
}
