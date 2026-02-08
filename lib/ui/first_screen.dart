import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/ui/page_home.dart';
import 'package:home_rent/ui/page_login.dart';
import 'package:home_rent/ui/page_signup.dart';
import 'package:home_rent/utils/responsive_screen.dart';
import 'package:home_rent/ui/page_custom_search.dart';

class FirstScreen extends StatelessWidget {
  late Screen size;

  FirstScreen({super.key}); // <-- fixed non-nullable issue

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    // Set status bar & navigation bar colors
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.white, // status bar color
      statusBarIconBrightness: Brightness.dark, // status bar icons color
      systemNavigationBarColor: Colors.white, // navigation bar color
      systemNavigationBarIconBrightness: Brightness.dark, // nav icons color
    ));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: <Widget>[
          TextButton.icon(
            icon: Icon(
              Icons.home,
              color: Colors.blue[700],
            ),

            
            label: Text(
             'SearchHomes',
              style: TextStyle(
                fontSize: size.getWidthPx(16),
                fontWeight: FontWeight.normal,
                color: Colors.blue[700],
              ),
            ),
            onPressed:  () {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (context) =>SearchPage()));
            },
          ),
        ],
      ),
      body: ListView(
        children: <Widget>[
          Container(
            color: Colors.white,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Padding(
                      padding: EdgeInsets.only(top: size.hp(7)),
                      child: Text(
                        'Find rental  that fit your',
                        
                        style: TextStyle(
                          fontSize: size.getWidthPx(20),
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.bold,
                          color: Color(0x991976d2),
                        ),
                      )),
                  Padding(
                    padding: EdgeInsets.only(bottom: size.hp(2)),
                    child: Text(
                       ' የኪራይ ቤቶችን ያግኙ',
                      style: TextStyle(
                        fontSize: size.getWidthPx(20),
                        fontStyle: FontStyle.normal,
                        fontWeight: FontWeight.bold,
                        color: Color(0x991976d2),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: size.hp(5),
                  ),
                  Image.asset(
                    'assets/landing_page.png',
                    width: size.wp(100),
                  ),
                  SizedBox(
                    height: size.hp(5),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: size.getWidthPx(30)),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        padding: EdgeInsets.symmetric(
                            vertical: size.getWidthPx(10),
                            horizontal: size.getWidthPx(24)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        'SIGN UP TO POST PROPERTY',
                       style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SignUpPage()));
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                        0, size.getWidthPx(5), 0, size.hp(6.5)),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                            vertical: size.getWidthPx(8),
                            horizontal: size.getWidthPx(70)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        elevation: 5,
                      ),
                      child: Text(
                        'SIGN IN',
                        style: TextStyle(color: Colors.blue[700]),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => LoginPage()));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  





  
  }
}
