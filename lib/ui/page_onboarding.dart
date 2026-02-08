import 'package:flutter/material.dart';
import 'package:home_rent/ui/page_splash.dart';
import 'package:home_rent/utils/Constants.dart';
import 'package:home_rent/widgets/dots_indicator.dart';
import 'package:home_rent/utils/utils.dart';
import '../LocalBindings.dart';
import 'intro_page.dart';

class OnBoardingPage extends StatefulWidget {
  final bool freeTrialEnabled; // add this

  const OnBoardingPage({super.key, required this.freeTrialEnabled});

  @override
  _OnBoardingPageState createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage> {
  final _controller = PageController();
  bool leadingVisibility = false;
  late Screen size;

  final List<Widget> _pages = [
    IntroPage(
      "assets/onboard_1.png",
      "Activity",
      "Browse verified rental homes, apartments, and rooms.\n\nFilter by location, price, and amenities to find the perfect place",
    ),
    IntroPage(
      "assets/onboard_2.png",
      "PhotoFIT",
      "Have a home to rent?\n\nAdd your property in minutes and reach thousands of potential tenants instantly",
    ),
    IntroPage(
      "assets/onboard_3.png",
      "PhotoLAPSE",
      "Chat with owners or renters, schedule visits, and manage everything in one secure platform.",
    ),
  ];

  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);
    bool isLastPage = currentPageIndex == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: <Widget>[
            pageViewFillWidget(),
            appBarWithButton(isLastPage, context),
            bottomDotsWidget(),
          ],
        ),
      ),
    );
  }

  Positioned bottomDotsWidget() {
    return Positioned(
      bottom: size.getWidthPx(20),
      left: 0.0,
      right: 0.0,
      child: DotsIndicator(
        controller: _controller,
        itemCount: _pages.length,
        color: colorCurve,
        onPageSelected: (int page) {
          _controller.animateToPage(
            page,
            duration: const Duration(milliseconds: 300),
            curve: Curves.ease,
          );
        },
      ),
    );
  }

  Positioned appBarWithButton(bool isLastPage, BuildContext context) {
    return Positioned(
      top: 0.0,
      left: 0.0,
      right: 0.0,
      child: SafeArea(
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          primary: false,
          centerTitle: true,
          leading: Visibility(
            visible: leadingVisibility,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                _controller.animateToPage(
                  currentPageIndex - 1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              },
            ),
          ),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                  top: size.getWidthPx(16),
                  right: size.getWidthPx(12),
                  bottom: size.getWidthPx(12)),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                onPressed: isLastPage
                    ? () async {
                        // Last Page Done Click
                      await LocalStorage.sharedInstance.setUserRef(
    key: Constants.isOnBoard,
    value: "1"
);

                     Navigator.pushReplacement(
  context,
  MaterialPageRoute(
      builder: (_) => OnBoardingPage(freeTrialEnabled: widget.freeTrialEnabled)), // ✅ pass it
);
                      }
                    : () {
                        _controller.animateToPage(
                          currentPageIndex + 1,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn,
                        );
                      },
                child: Text(
                  isLastPage ? 'DONE' : 'NEXT',
                  style: TextStyle(
                    fontFamily: 'Exo2',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Positioned pageViewFillWidget() {
    return Positioned.fill(
      child: PageView.builder(
        controller: _controller,
        itemCount: _pages.length,
        itemBuilder: (BuildContext context, int index) {
          return _pages[index % _pages.length];
        },
        onPageChanged: (int p) {
          setState(() {
            currentPageIndex = p;
            leadingVisibility = currentPageIndex != 0;
          });
        },
      ),
    );
  }
}
