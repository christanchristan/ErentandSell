// custom_search_page.dart
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:home_rent/LocalBindings.dart';
import 'package:home_rent/ui/page_search.dart';
import 'package:home_rent/utils/responsive_screen.dart';

import 'package:home_rent/widgets/widgets.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:home_rent/model/house.dart';
import 'package:home_rent/ui/house_detail.dart';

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
  const CustomSearchPage({super.key});

  @override
  CustomSearchState createState() => CustomSearchState();
}

class CustomSearchState extends State<CustomSearchPage> {
  final _formKey = GlobalKey<FormState>();
  late Screen size;
List<String> localities = [];
String? _selectedLocality;

  var citiesList = [
    "Addis Ababa",
    "Dire Dawa",
    "Gondar",
    "Mekelle",
    "Adama",
    "Bahir Dar",
    "Hawassa",
    "Jimma",
    "Bishoftu",
    "Kombolcha",
    "Harar",
    "Sodo",
    "Shashamene",
    "Hosaena",
    "Arba Minch",
    "Adigrat",
    "Debre Markos",
    "Debre Birhan",
    "Jijiga",
    "Ziway",
    "Dila",
    "Hagere Hiywet",
    "Gambela",
    "Axum",
    "Waliso",
    "Yirga Alem",
    "Mojo",
    "Goba",
    "Shakiso",
    "Felege Neway",
    "Areka",
    "Boditi",
    "Debre Tabor",
    "Jinka",
    "Gimbi",
    "Asbe Teferi",
    "Butajira",
    "Asosa",
    "Metu",
    "Agaro",
    "Kibre Mengist",
    "Maychew",
    "Werota",
    "Dembi Dolo",
    "Fiche",
    "Mendi",
    "Kemise",
    "Melka Awash",
    "Dodola",
    "Adet",
    "Robit",
    "Asaita",
    "Bedele",
    "Nejo",
    "Sebeta",
    "Bati",
    "Bonga",
    "Bako",
    "Yabelo",
    "Wenji",
    "Ginir",
    "Gebre Guracha",
    "Bichena",
    "Gelemso",
    "Shambu",
    "Abomsa",
    "Mizan Teferi",
    "Wendo",
    "Huruta",
    "Hirna",
    "Dejen",
    "Dabat",
    "Awash",
    "Leku",
    "Gewane",
    "Lalibela",
    "Gidole",
    "Debre Werk",
    "Tulu Bolo",
    "Negele Borana",
    "Tepi",
    "Wolkite",
    "Bale Robe",
    "Alaba Kulito",
    "Areka",
    "Wukro",
    "Bure",
    "Moyi",
    "Chencha",
    "Woldiya",
    "Kobo",
    "Tulu Bolo",
    "Holeta",
    "Melka Awash",
    "Werota",
  ];


 var propertyType = [
  'House', 'Apartment', 'Room', 'Studio', 'Villa','RealEstate', 'Shop', 'Office', 'Commercial shops', 
  'Car', 'Motorbike', 'Bicycles', 'Excavators', 'Generators', 'Water pumps', 'Warehouses', 'TrucksVans', 
  'BoatsYachts', 'Wedding accessories', 'Cameras video equipment', 'Sound systems / lighting'
];
// Add 2 more icons for the last 2 property types
var propertyIcon = [
  "House.PNG", "Apartment.PNG", "Room.PNG", "Studio.PNG",
  "Studio.PNG", "Villa.PNG","RealEstate.PNG","Shop.PNG", "Office.PNG",
  "bunglow.png", "pg.png", "hostel.png", "flat.png",
  "bunglow.png", "pg.png", "hostel.png", "flat.png",
  "bunglow.png", "pg.png", "hostel.png", "flat.png",
  "camera.png", "sound.png"  // <-- added missing icons
];
var propertyColor = [
  Color(0xff3ABBFA),
  Color(0xffFBBF36),
  Color(0xff83E934),
  Color(0xffA7A4FC),
  Color(0xff3ABBFA),
  Color(0xffFBBF36),
  Color(0xff83E934),
  Color(0xffA7A4FC),
  Color(0xff3ABBFA),
  Color(0xffFBBF36),
  Color(0xff83E934),
  Color(0xffA7A4FC),
  Color(0xff3ABBFA),
  Color(0xffFBBF36),
  Color(0xff83E934),
  Color(0xffA7A4FC),
  Color(0xff3ABBFA),
  Color(0xffFBBF36),
  Color(0xff83E934),
  Color(0xffA7A4FC),
];



// Repeat to match propertyType length

  static double _minlowerValue = 0.0;
  static double _maxupperValue = 5000.0;

  static double _lowerValue = 20.0;
  static double _upperValue = 80.0;

  String _lowerValueFormatted =
      NumberFormat.compact(locale: 'en_US').format(_lowerValue * 100);
  String _upperValueFormatted =
      NumberFormat.compact(locale: 'en_US').format(_upperValue * 100);

  int _selectedIndex = -1;
  String _locality = '';
  String _city = '';
  var _selectedProperty = [];
  var _selectedRoom = [];
  bool _shareRoom = false;

  // -------------------- FIREBASE DATA --------------------
  List<HouseFormData> houseList = [];

  @override
  void initState() {
    super.initState();
     _loadLocalities(); // <-- new
    _loadPropertiesFromFirebase();

    
  }
  void _loadLocalities() async {
  try {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('houses')
        .orderBy('address.locality')
        .get();

    final localitySet = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['address']['locality'] as String?;
    }).where((loc) => loc != null).cast<String>().toSet();

    setState(() {
      localities = localitySet.toList();
    });
  } catch (e) {
    print("Error loading localities: $e");
  }
}

  void _loadPropertiesFromFirebase() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('houses')
          .orderBy('createdAt', descending: true)
          .get();

      houseList = snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return HouseFormData.fromMap(data, docId: doc.id);
      }).toList();

      setState(() {});
    } catch (e) {
      print("Error loading houses: $e");
    }
  }

void _search() async {
  try {
    // Build filters map
    Map<String, dynamic> filters = {
      'city': _city.isNotEmpty ? _city : null,
      'locality': _locality.isNotEmpty ? _locality : null,
      'propertyTypes': _selectedProperty.isNotEmpty
          ? _selectedProperty.map((i) => propertyType[i]).toList()
          : null,
      'rooms': _selectedRoom.isNotEmpty ? _selectedRoom : null,
      'sharedRoom': _shareRoom ? true : null,
      'minPrice': (_lowerValue * 100).toInt(),
      'maxPrice': (_upperValue * 100).toInt(),
    };

    // Remove empty or null values
    filters.removeWhere((key, value) =>
        value == null || (value is List && value.isEmpty));

    // Firestore query
    Query query = FirebaseFirestore.instance.collection('houses');

   if (filters['city'] != null && filters['city'] != '') {
      query = query.where('address.city', isEqualTo: filters['city']);
    }

if (filters['locality'] != null && filters['locality'] != '') {
  query = query.where('address.locality', isEqualTo: filters['locality']);
}

      if (filters['propertyTypes'] != null) {
      query = query.where('propertyName', whereIn: filters['propertyTypes']);
    }


    if (filters['rooms'] != null) {
      query = query.where('room', whereIn: filters['rooms']);
    }
    if (filters['sharedRoom'] != null) {
      query = query.where('sharedRoom', isEqualTo: true);
    }
    if (filters['minPrice'] != null && filters['maxPrice'] != null) {
      query = query
          .where('propertyPrice', isGreaterThanOrEqualTo: filters['minPrice'])
          .where('propertyPrice', isLessThanOrEqualTo: filters['maxPrice']);
    }

    query = query.orderBy('createdAt', descending: true);

    QuerySnapshot snapshot = await query.get();

    List<HouseFormData> searchResults = snapshot.docs.map((doc) {
      var data = doc.data() as Map<String, dynamic>;
      return HouseFormData.fromMap(data, docId: doc.id);
    }).toList();

    // Navigate to SearchResultPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultPage(
          filters: filters,
          searchResults: searchResults,
        ),
      ),
    );
  } catch (e) {
    print("Error searching houses: $e");
    Fluttertoast.showToast(msg: "Error searching houses: $e");
  }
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

  // -------------------- UI WIDGETS --------------------

  Padding leftAlignText(
      {text, leftPadding, textColor, fontSize, fontWeight}) {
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

 Padding buildChoiceChip(int index, String chipName) {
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
            _selectedIndex = index;   // track selected chip
            _city = citiesList[index]; // <-- assign selected city
          });
        } else {
          setState(() {
            _selectedIndex = -1;
            _city = ''; // clear city if chip is deselected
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
        "${NumberFormat.compact(locale: 'en_US').format(_lowerValue * 100)} Br",
        "${NumberFormat.compact(locale: 'en_US').format(_upperValue * 100)} Br",
      ),
      onChanged: (RangeValues values) {
        FocusScope.of(context).requestFocus(FocusNode());
        setState(() {
          _lowerValue = values.start;
          _upperValue = values.end;
          _lowerValueFormatted =
              NumberFormat.compact(locale: 'en_US').format(_lowerValue * 100);
          _upperValueFormatted =
              NumberFormat.compact(locale: 'en_US').format(_upperValue * 100);
        });
      },
    );
  }


Widget _localityDropdown() {
  return Container(
    padding: EdgeInsets.all(size.getWidthPx(8)),
    child: DropdownButton<String>(
      value: _locality.isEmpty ? null : _locality,
      hint: Text("Select locality"),
      isExpanded: true,
      items: localities.map((loc) {
        return DropdownMenuItem<String>(
          value: loc,
          child: Text(loc),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _locality = value ?? '';
        });
      },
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
           _localityDropdown(),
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
      i,
      propertyType[i],
      i < propertyIcon.length ? propertyIcon[i] : "default.png",
      i < propertyColor.length ? propertyColor[i] : Colors.grey,
  )
              ],
            ),
            SizedBox(height: size.hp(2)),
            leftAlignText(
                text:
                    "Rent Range (Birr): $_lowerValueFormatted Br to $_upperValueFormatted Br",
                leftPadding: size.getWidthPx(16),
                textColor: textPrimaryColor,
                fontSize: size.getWidthPx(16)),
            SizedBox(height: size.hp(1.5)),
            _buildRangeSlider(),
            Row(
              children: [
                SizedBox(width: size.wp(4)),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text("${_lowerValueFormatted} Br")),
                Spacer(),
                Align(
                    alignment: Alignment.centerRight,
                    child: Text("${_upperValueFormatted} Br")),
                SizedBox(width: size.wp(4)),
              ],
            ),
            
          
            getSubmitButton(),
            SizedBox(height: size.hp(3)),
          ],
        ),
      ),
    );
  }
}
