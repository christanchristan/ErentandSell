// custom_search_page.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:home_rent/LocalBindings.dart';
import 'package:home_rent/ui/page_search.dart';
import 'package:home_rent/utils/responsive_screen.dart';
import 'package:home_rent/utils/utils.dart';
import 'package:home_rent/widgets/widgets.dart';

// Define your colors
const Color colorCurve = Color(0xFF42A5F5);
const Color backgroundColor = Colors.white;
const Color textPrimaryColor = Colors.black87;

List<String> roomList = <String>[
  '1BHK',
  '2BHK',
  '3BHK',
  '4BHK',
  '4+BHK',
];

class CustomSearchPage extends StatefulWidget {
  @override
  CustomSearchState createState() => CustomSearchState();
}

class CustomSearchState extends State<CustomSearchPage> {
  final _formKey = GlobalKey<FormState>();
  late Screen size;

  var citiesList = [
  "Addis Ababa",
  "Dire Dawa",
  "Adama",
  "Bahir Dar",
  "Hawassa",
  "Mekelle",
  "Gondar",
  "Jimma",
  "Jijiga",
  "Dessie"
];


  var propertyType = ["Home", "Paying Guest", "Hostel", "Apartment"];
  var propertyIcon = ["bunglow.png", "pg.png", "hostel.png", "flat.png"];
  var propertyColor = [
    Color(0xff3ABBFA),
    Color(0xffFBBF36),
    Color(0xff83E934),
    Color(0xffA7A4FC)
  ];

  static double _minlowerValue = 0.0;
  static double _maxupperValue = 100.0;

  static double _lowerValue = 20.0;
  static double _upperValue = 80.0;

  String _lowerValueFormatted = NumberFormat.compactCurrency(
          decimalDigits: 0, symbol: '\u20b9')
      .format(_lowerValue * 1000);
  String _upperValueFormatted = NumberFormat.compactCurrency(
          decimalDigits: 0, symbol: '\u20b9')
      .format(_upperValue * 1000);

  int _selectedIndex = -1;
  String _locality = '';
  var _selectedProperty = [];
  var _selectedRoom = [];
  bool _shareRoom = false;

  @override
  void initState() {
    super.initState();
  }

  void _search() async {
  // Get the currently logged-in Firebase user
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    Fluttertoast.showToast(msg: "Please login to search properties");
    return;
  }

  // Navigate to SearchResultPage, passing the UID instead of userRef
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SearchResultPage(userRef: user.uid),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);
    return Scaffold(
      body: Stack(
        children: <Widget>[
          ClipPath(
            clipper: UpperClipper(),
            child: Container(
              height: size.getWidthPx(240),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorCurve, colorCurve],
                ),
              ),
            ),
          ),
          Container(
            child: Form(
              key: _formKey,
              child: ListView(
                children: <Widget>[
                  Container(
                    padding: EdgeInsets.only(top: size.getWidthPx(10)),
                    child: Column(
                      children: <Widget>[
                        preferenceTitleWidget(),
                        SizedBox(height: size.getWidthPx(1)),
                        preferenceUpperBoxCard(),
                      ],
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

  Padding leftAlignText({text, leftPadding, textColor, fontSize, fontWeight}) {
    return Padding(
      padding: EdgeInsets.only(left: leftPadding),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text ?? "",
            textAlign: TextAlign.left,
            style: TextStyle(
                fontFamily: 'Exo2',
                fontSize: fontSize,
                fontWeight: fontWeight ?? FontWeight.w500,
                color: textColor)),
      ),
    );
  }

  Padding buildChoiceChip(index, chipName) {
    return Padding(
      padding: EdgeInsets.only(left: size.getWidthPx(8)),
      child: ChoiceChip(
        backgroundColor: backgroundColor,
        selectedColor: colorCurve,
        labelStyle: TextStyle(
            fontFamily: 'Exo2',
            color: (_selectedIndex == index) ? backgroundColor : textPrimaryColor),
        elevation: 4.0,
        padding: EdgeInsets.symmetric(
            vertical: size.getWidthPx(4), horizontal: size.getWidthPx(12)),
        selected: (_selectedIndex == index),
        label: Text(chipName),
        onSelected: (selected) {
          FocusScope.of(context).requestFocus(FocusNode());
          if (selected) {
            setState(() {
              _selectedIndex = index;
            });
          }
        },
      ),
    );
  }

  Padding buildPropertyChip(index, chipName, chipImage, chipColor) {
    return Padding(
      padding: (index == 0)
          ? EdgeInsets.only(left: size.getWidthPx(10))
          : EdgeInsets.only(left: size.getWidthPx(25)),
      child: Transform(
        transform: Matrix4.identity()..scale(1.13),
        child: InputChip(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(size.getWidthPx(5))),
          avatar: CircleAvatar(
              backgroundColor: chipColor,
              child: Image.asset(
                'assets/icons/' + chipImage,
                width: double.infinity,
              )),
          backgroundColor: backgroundColor,
          selectedColor: Colors.black.withOpacity(0.3),
          labelStyle: TextStyle(
              fontFamily: 'Exo2',
              color: (_selectedProperty.contains(index))
                  ? backgroundColor
                  : textPrimaryColor),
          elevation: 4.0,
          padding: EdgeInsets.symmetric(
              vertical: size.getWidthPx(4), horizontal: size.getWidthPx(12)),
          selected: (_selectedProperty.contains(index)),
          label: Text(chipName),
          onSelected: (selected) {
            FocusScope.of(context).requestFocus(FocusNode());
            setState(() {
              if (selected) {
                _selectedProperty.add(index);
              } else {
                _selectedProperty.remove(index);
              }
            });
          },
        ),
      ),
    );
  }

  Widget buildRoomChip() {
    return Container(
      height: size.hp(10.5),
      width: size.wp(80),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              roomButton("1RK"),
              SizedBox(width: size.wp(1)),
              roomButton("1BHK"),
              SizedBox(width: size.wp(1)),
              roomButton("2BHK"),
            ],
          ),
          SizedBox(height: size.hp(0.5)),
          Row(
            children: <Widget>[
              roomButton("3BHK"),
              SizedBox(width: size.wp(1)),
              roomButton("4BHK"),
              SizedBox(width: size.wp(1)),
              roomButton("4+BHK"),
            ],
          ),
        ],
      ),
    );
  }



  Widget roomButton(String room) {
    return Expanded(
      child: Container(
        color: _selectedRoom.contains(room)
            ? Colors.black.withOpacity(0.3)
            : backgroundColor,
        height: size.hp(5),
        child: TextButton(
          child: Text(
            room,
            style: TextStyle(
                fontFamily: 'Exo2',
                color: _selectedRoom.contains(room)
                    ? backgroundColor
                    : textPrimaryColor),
          ),
          onPressed: () {
            FocusScope.of(context).requestFocus(FocusNode());
            setState(() {
              if (_selectedRoom.contains(room)) {
                _selectedRoom.remove(room);
              } else {
                _selectedRoom.add(room);
              }
            });
          },
        ),
      ),
    );
  }

  Widget preferenceTitleWidget() {
    return Row(
      children: <Widget>[
        IconButton(
          padding: EdgeInsets.fromLTRB(1, 1, 0, 0),
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
          child: Text(
            "Customize Your Search",
            style: TextStyle(
                fontFamily: 'Exo2',
                fontSize: size.getWidthPx(24),
                fontWeight: FontWeight.w900,
                color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildRangeSlider() {
    return RangeSlider(
      min: _minlowerValue,
      max: _maxupperValue,
      divisions: 100,
      values: RangeValues(_lowerValue, _upperValue),
      labels: RangeLabels(
        NumberFormat.compactCurrency(decimalDigits: 0, symbol: '\u20b9')
            .format(_lowerValue * 1000),
        NumberFormat.compactCurrency(decimalDigits: 0, symbol: '\u20b9')
            .format(_upperValue * 1000),
      ),
      onChanged: (RangeValues values) {
        FocusScope.of(context).requestFocus(FocusNode());
        setState(() {
          _lowerValue = values.start;
          _upperValue = values.end;
          _lowerValueFormatted = NumberFormat.compactCurrency(
                  decimalDigits: 0, symbol: '\u20b9')
              .format(_lowerValue * 1000);
          _upperValueFormatted = NumberFormat.compactCurrency(
                  decimalDigits: 0, symbol: '\u20b9')
              .format(_upperValue * 1000);
        });
      },
    );
  }

  Widget _searchField() {
    return Container(
      padding: EdgeInsets.all(size.getWidthPx(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Container(
              height: size.getWidthPx(40),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade400, width: 1.0),
                  borderRadius: BorderRadius.circular(8.0)),
              child: TextFormField(
                style: TextStyle(fontFamily: 'Exo2'),
                onChanged: (val) {
                  setState(() {
                    _locality = val;
                  });
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: colorCurve),
                  hintText: 'Search by area or locality',
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget getSharedRoomCheck() {
    return Row(
      children: <Widget>[
        SizedBox(width: size.getWidthPx(10)),
        Checkbox(
          value: _shareRoom,
          onChanged: (bool? value) {
            FocusScope.of(context).requestFocus(FocusNode());
            setState(() {
              _shareRoom = value ?? false;
            });
          },
        ),
        Text("Shared Room"),
      ],
    );
  }

  Widget getSubmitButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size.getWidthPx(5)),
      child: Container(
        color: colorCurve,
        width: size.wp(78),
        height: size.hp(8),
        child: TextButton(
          child: Text(
            "SEARCH",
            style: TextStyle(
                fontFamily: 'Exo2',
                color: Colors.white,
                fontSize: size.getWidthPx(20)),
          ),
          onPressed: () {
            FocusScope.of(context).requestFocus(FocusNode());
            Fluttertoast.showToast(msg: "Searching");
            _search();
          },
        ),
      ),
    );
  }

  Card preferenceUpperBoxCard() {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: EdgeInsets.symmetric(
          horizontal: size.getWidthPx(12), vertical: size.getWidthPx(12)),
      child: Container(
        child: Column(
          children: <Widget>[
            SizedBox(height: size.hp(2)),
            leftAlignText(
                text: "Featured Cities :",
                leftPadding: size.getWidthPx(16),
                textColor: textPrimaryColor,
                fontSize: size.getWidthPx(16)),
            HorizontalList(
              children: [
                for (int i = 0; i < citiesList.length; i++)
                  buildChoiceChip(i, citiesList[i])
              ],
            ),
            SizedBox(height: size.hp(1)),
            _searchField(),
            SizedBox(height: size.hp(2)),
            leftAlignText(
                text: "Looking For:",
                leftPadding: size.getWidthPx(16),
                textColor: textPrimaryColor,
                fontSize: size.getWidthPx(16)),
            HorizontalList(
              children: [
                for (int i = 0; i < propertyType.length; i++)
                  buildPropertyChip(
                      i, propertyType[i], propertyIcon[i], propertyColor[i])
              ],
            ),
            SizedBox(height: size.hp(2)),
            leftAlignText(
                text: "Rent Range (Birr): $_lowerValueFormatted Br to $_upperValueFormatted Br",
                leftPadding: size.getWidthPx(16),
                textColor: textPrimaryColor,
                fontSize: size.getWidthPx(16)),
            SizedBox(height: size.hp(1.5)),
            _buildRangeSlider(),
            Row(
              children: [
                SizedBox(width: size.wp(4)),
                Align(alignment: Alignment.centerLeft, child: Text(_lowerValueFormatted)),
                Spacer(),
                Align(alignment: Alignment.centerRight, child: Text(_upperValueFormatted)),
                SizedBox(width: size.wp(4)),
              ],
            ),
            SizedBox(height: size.hp(2)),
            leftAlignText(
                text: "Number of Rooms:",
                leftPadding: size.getWidthPx(16),
                textColor: textPrimaryColor,
                fontSize: size.getWidthPx(16)),
            SizedBox(height: size.hp(2)),
            buildRoomChip(),
            SizedBox(height: size.hp(1)),
            getSharedRoomCheck(),
            SizedBox(height: size.hp(5)),
            getSubmitButton(),
            SizedBox(height: size.hp(3)),
          ],
        ),
      ),
    );
  }
}
