import 'dart:typed_data';
import 'dart:io';
import 'package:home_rent/model/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:home_rent/model/house.dart';
// Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:home_rent/ui/page_home.dart';
import 'package:home_rent/ui/page_house_detail.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';
import 'dart:core';
import 'dart:async';
import 'package:home_rent/ui/page_add_media.dart';
import 'package:firebase_storage/firebase_storage.dart';



// ---------------- GLOBAL VARIABLES ----------------
List<String> _filters = [];
List<String> imageDataPath = [];

String? _locality, _city, _state, _address, _pincod, _hono;
String? _buildup, _monthly, _propertyName,_deposit;
String? _detail, _beds, _bath;
String? _farnistatus;
String _preferedType = "Anyone";
String? _propert;
const String defaultHouseImage =
    'https://picsum.photos/400/300';

    

//List<String> _filters = []; // facilities
List<XFile> images = [];    // step 9 images
List<XFile> videos = [];    // step 9 videos (if implemented)

int _value = 0;
 final user = FirebaseAuth.instance.currentUser;

  String userReference = user?.uid ?? "unknownUser";
// ---------------- ADD HOUSE PAGE ----------------

class AddHouse extends StatefulWidget {
   final String? docRef;
  final String? ownerRef; 
 
  AddHouse({Key? key, this.docRef, this.ownerRef}) : super(key: key);
  // Named parameter constructor
 
  @override
  State<AddHouse> createState() => AddHouseState();
}

class AddHouseState extends State<AddHouse> {
  late String? ownerRef;

  @override
  void initState() {
    super.initState();
    ownerRef = widget.docRef; // access the docRef from the widget
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        title: const Text('Post Your Rental Home'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Wall(ownerRef: ownerRef), // pass ownerRef to your Wall widget if needed
    );
  }
}


List<String> _filter = <String>[];
final databaseReference = FirebaseFirestore.instance;
late DocumentReference ref;
 late DocumentReference addd;
 late String _ownname;
 late String _owndetail;
late String _ownnumber;

int groupValue = 0;












// ---------------- WALL FORM ----------------
class Wall extends StatefulWidget {
  final String? ownerRef; // pass user ID

  Wall({Key? key, this.ownerRef}) : super(key: key);

  @override
  _WallState createState() => _WallState();
}

class _WallState extends State<Wall> {
  final _formKey = GlobalKey<FormState>();

 bool validateAndSave() {
  
  
  final form = _formKey.currentState!;
  if (form.validate()) {
    form.save();
   final houseData = HouseFormData(
  locality: _locality ?? "",
  city: _city ?? "",
  state: _state ?? "",
  society: _address ?? "",
  pincode: _pincod ?? "",
  houseNo: _hono ?? "",
);

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => Secondpage(
      houseData: houseData,
    ),
  ),
);
    return true;
  }



  return false;
}





 @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Center(
          child: Container(
            color: Colors.grey[300],
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Card(
              margin: const EdgeInsets.only(
                bottom: 10.0,
                left: 20.0,
                right: 20.0,
                top: 15.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Container(
                margin: const EdgeInsets.all(15.0),
                color: Colors.white,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[

                      /// ---------------- PROPERTY NAME ----------------
                      TextFormField(
                        initialValue: _propertyName,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Property Name',
                          hintText: 'e.g. 2 BHK Apartment',
                        ),
                        onSaved: (value) => _propertyName = value,
                        validator: (value) =>
                            (value == null || value.isEmpty)
                                ? 'Property name is required'
                                : null,
                      ),

                      const SizedBox(height: 20),

                      /// ---------------- ADDRESS TITLE ----------------
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Align(
                            alignment: Alignment.topLeft,
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10.0),
                              child: Icon(
                                Icons.my_location,
                                size: 30.0,
                                color: Colors.blue[400],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(0, 0, 0, 3),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Color.fromARGB(
                                          255, 67, 138, 197),
                                      width: 3.0,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'ADDRESS',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black.withOpacity(0.7),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      /// ---------------- LOCALITY ----------------
                      TextFormField(
                        textCapitalization:
                            TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Locality',
                          hintText: _locality,
                        ),
                        onSaved: (value) => _locality = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'Locality is required'
                                : null,
                      ),

                      /// ---------------- CITY ----------------
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'City'),
                        onSaved: (value) => _city = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'City is required'
                                : null,
                      ),

                      /// ---------------- STATE ----------------
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'State'),
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 16.0,
                        ),
                        onSaved: (value) => _state = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'State is required'
                                : null,
                      ),

                      /// ---------------- HOUSE NO ----------------
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'House No.'),
                        style: const TextStyle(
                          fontFamily: "Poppins",
                          fontSize: 16.0,
                        ),
                        onSaved: (value) => _hono = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'Please enter house number'
                                : null,
                      ),

                      /// ---------------- SOCIETY ----------------
                      TextFormField(
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Society Name",
                          contentPadding: EdgeInsets.only(
                            top: 20.0,
                            bottom: 20.0,
                          ),
                        ),
                        onSaved: (value) => _address = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'Society name is required'
                                : null,
                      ),

                      /// ---------------- PIN CODE ----------------
                      TextFormField(
                        decoration:
                            const InputDecoration(labelText: 'Pin-Code'),
                        keyboardType: TextInputType.number,
                        onSaved: (value) => _pincod = value,
                        validator: (value) =>
                            (value?.isEmpty ?? true)
                                ? 'Pin code is required'
                                : null,
                      ),

                      /// ---------------- BUTTON ----------------
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding:
                              const EdgeInsets.only(top: 20.0),
                          child: ElevatedButton(
                            onPressed: validateAndSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              elevation: 4.0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(30.0),
                              ),
                            ),
                            child: const Text(
                              'Next',
                              style:
                                  TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}





class Secondpage extends StatefulWidget {
  final HouseFormData houseData;

  const Secondpage({Key? key, required this.houseData}) : super(key: key);

  @override
  _MyFlutterAppState createState() => _MyFlutterAppState();
}

class _MyFlutterAppState extends State<Secondpage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Post Your Rental Home"),
        backgroundColor: Colors.blue[700],
        leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, false)),
      ),
    body: Inte()
    );
  }
}



class Inte extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _InteState();
  }
}



class _InteState extends State<Inte> {
  final _formKey1 = GlobalKey<FormState>();
  // String _buildup;
  // String _monthly;
  // String _deposit;

bool validateAndSave() {
  final form = _formKey1.currentState;
  if (form != null && form.validate()) {
    form.save();
  print('_Buildup: ${_buildup ?? "Not set"}');
print('_Monthly rent: ${_monthly ?? "Not set"}');
print('_Deposit: ${_deposit ?? "Not set"}');
print('_Facilities: ${_filter.isNotEmpty ? _filter.join(', ') : "None"}');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Thirdpage()),
    );
    return true;
  }
  return false;
}

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey1,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          color: Colors.grey[300],
          child: Card(
            margin: EdgeInsets.only(
                bottom: 10.0, left: 20.0, right: 20.0, top: 15.0),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0)),
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              margin: EdgeInsets.only(top: 15.0, bottom: 15.0),
              color: Colors.white,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                    bottom: 20.0, left: 20.0, right: 20.0, top: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Row(
                      //PROPERTY TYPE
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: new EdgeInsets.fromLTRB(0, 0, 0, 3),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    //                   <--- left side
                                    color: const Color.fromARGB(255, 94, 162, 218),
                                    width: 3.0,
                                  ),
                                ),
                              ),
                              child: Text(
                                'PROPERTY TYPE',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      //PROPERTY LIST
                      children: <Widget>[
                        //MyPropertyOptions(),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.only(bottom: 10.0, top: 5.0),
                            width: MediaQuery.of(context).size.width,
                            //color: Colors.black,
                            child: MyPropertyOptions(),
                          ),
                        )
                        //FacilitiesFilter(),
                      ],
                    ),

                    Divider(
                      color: Colors.black,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      //FACILITYS
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: new EdgeInsets.fromLTRB(0, 0, 0, 3),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    //                   <--- left side
                                    color: const Color.fromARGB(255, 136, 188, 230),
                                    width: 3.0,
                                  ),
                                ),
                              ),
                              child: Text(
                                'FACILITIES',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      //FACILITYS LIST
                      children: <Widget>[
                        //MyPropertyOptions(),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.only(bottom: 10.0, top: 5.0),
                            width: MediaQuery.of(context).size.width,
                            child: FacilitiesFilter(),
                          ),
                        )
                      ],
                    ),

                    Divider(
                      color: Colors.black,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      //FURNISHING STATUS
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: new EdgeInsets.fromLTRB(0, 0, 0, 3),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    //                   <--- left side
                                    color: const Color.fromARGB(255, 85, 125, 157),
                                    width: 3.0,
                                  ),
                                ),
                              ),
                              child: Text(
                                'FURNISHING STATUS',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      //FURNISHING STATUS LIST
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.only(top: 5.0, bottom: 10.0),
                            child: MyStatefulWidget(),
                          ),
                        )
                      ],
                    ),
                    Divider(
                      color: Colors.black,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      //BUILDUP AREA STATUS
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: new EdgeInsets.fromLTRB(0, 0, 0, 3),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    //                   <--- left side
                                    color: const Color.fromARGB(255, 96, 162, 215),
                                    width: 3.0,
                                  ),
                                ),
                              ),
                              child: Text(
                                'BUILD UP AREA',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      //MONTHLY RENT STATUS
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: new EdgeInsets.fromLTRB(0, 0, 0, 3),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    //                   <--- left side
                                    color: const Color.fromARGB(255, 90, 142, 184),
                                    width: 3.0,
                                  ),
                                ),
                              ),
                              child: Text(
                                'MONTHLY RENT',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      //MONTHLY RENT STATUS ENTRY
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.only(top: 5.0, bottom: 10.0),
                            child: Container(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      decoration: new InputDecoration(
                                        hintText: 'Monthly Rent in Birr',
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.all(10.0),
                                      ),
                                      onSaved: (String? value) {
                                        _monthly = value;
                                      },
                                      validator: (value) => (value?.isEmpty ?? true)
                                          ? 'Monthly Rent is required'
                                          : null,
                                      keyboardType: TextInputType.number,
                                      style: new TextStyle(
                                        fontFamily: "Poppins",
                                      ),
                                    ),
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      text: "Birr/Month",
                                      style: TextStyle(
                                        fontSize: 18.0,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      ],
                    ), //ends

                    
                    Row(
                      //DEPOSIT AMOUNT STATUS ENTRY
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.only(top: 5.0, bottom: 10.0),
                            child: Container(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      decoration: new InputDecoration(
                                        hintText: 'Deposit Amount in Birr',
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.all(10.0),
                                      ),
                                      onSaved: (String ?value) {
                                        _deposit = value;
                                      },
                                      validator: (value) => (value?.isEmpty ?? true) ?
                                           'Deposit Amount is required'
                                          : null,
                                      keyboardType: TextInputType.number,
                                      style: new TextStyle(
                                        fontFamily: "Poppins",
                                      ),
                                    ),
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      text: "Birr              ",
                                      style: TextStyle(
                                        fontSize: 18.0,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      ],
                    ), //ends

                    Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child:
                         ElevatedButton(
  onPressed: () {
    if (validateAndSave()) {
      // Navigate to Step 9: Media
// CORRECT
Map<String, dynamic> HouseFormData = {

 'buildup': _buildup,
  'monthly': _monthly,
  'deposit': _deposit,
  'locality': _locality,
  'city': _city,
  'state': _state,
  'address': _address, // society
  'pincode': _pincod,
  'houseNo': _hono,
  'farnistatus': _farnistatus,
  'propertyType': _propert,
  // add other form fields here
};

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(
        title: Text("Step 2: Media"), // optional
      ),
      body: Finalfm(
        HouseFormData: HouseFormData, // pass the form data
      ),
    ),
  ),
);


    }
  },
  child: Text('Next'),
),

                       
                        )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyPropertyOptions extends StatefulWidget {
  @override
  _MyPropertyOptionsState createState() => _MyPropertyOptionsState();
}

class _MyPropertyOptionsState extends State<MyPropertyOptions> {
  int _value = 0;
  String? _propert;

  @override
  Widget build(BuildContext context) {
    return Material( // <-- this ensures Material widgets work
      child: Center(
        child: Wrap(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
              child: ChoiceChip(
                pressElevation: 0.0,
                backgroundColor: Colors.grey[300],
                selectedColor: Colors.black.withOpacity(0.3),
                label: Text("Studio"),
                selected: _value == 1,
                onSelected: (bool selected) {
                  setState(() {
                    _value = selected ? 1 : 0;
                    _propert = 'HOUSE';
                  });
                },
              ),
            ),
            // ... other ChoiceChips
          ],
        ),
      ),
    );
  }
}






class ActorFilterEntry {
  const ActorFilterEntry(this.name, this.initials);
  final String name;
  final String initials;
}

class FacilitiesFilter extends StatefulWidget {
  @override
  State createState() => FacilitiesFilterState();
}

class FacilitiesFilterState extends State<FacilitiesFilter> {
  final List<ActorFilterEntry> _cast = <ActorFilterEntry>[
    const ActorFilterEntry('Air Conditioner', 'AC'),
    const ActorFilterEntry('Washing Machine', 'WM'),
    const ActorFilterEntry('Car Parking', 'CP'),
    const ActorFilterEntry('Wi-Fi', 'WF'),
    const ActorFilterEntry('Tiffin Facility', 'TF'),
    const ActorFilterEntry('24x7 Water Supply', 'WF'),
    const ActorFilterEntry('Garden', 'GR'),
    const ActorFilterEntry('Lift', 'LF'),
    const ActorFilterEntry('24x7 CCTV', 'CC'),
    const ActorFilterEntry('Swimming Pool', 'SP'),
    const ActorFilterEntry('Security', 'SC'),
    const ActorFilterEntry('Children Park', 'CP'),
    const ActorFilterEntry('Gym', 'GY'),
    const ActorFilterEntry('HouseKeeping', 'HK'),
    const ActorFilterEntry('Fire Safety', 'FS'),
  ];

  Iterable<Widget> get actorWidgets sync* {
    for (ActorFilterEntry actor in _cast) {
      yield Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: FilterChip(
          label: Text(
            actor.name,
            style: new TextStyle(fontSize: 11.0),
          ),
          selected: _filters.contains(actor.name),
          onSelected: (bool value) {
            setState(() {
              if (value) {
                _filters.add(actor.name);
              } else {
                _filters.removeWhere((String name) {
                  return name == actor.name;
                });
              }
            });
          },
        ),
      );
    }
  }










































































  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Wrap(
          children: actorWidgets.toList(),
        ),
        Text('Look for: ${_filters.join(', ')}'),
      ],
    );
  }
}

class MyStatefulWidget extends StatefulWidget {
  MyStatefulWidget({Key? key}) : super(key: key);

  @override
  _MyStatefulWidgetState createState() => _MyStatefulWidgetState();
}

class _MyStatefulWidgetState extends State<MyStatefulWidget> {
  // int groupValue=1;

  Widget build(BuildContext context) {
    return Column(
      //child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          child: Row(
            children: <Widget>[
          Radio<int>(
  value: 1,
  groupValue: groupValue,
  activeColor: const Color.fromARGB(255, 113, 185, 244),
  onChanged: (e) => e != null ? something(e) : null,
), Text(
                'Fully Furnished',
                style: TextStyle(fontSize: 18.0),
              ),
            ],
          ),
        ),
        Container(
          child: Row(
            children: <Widget>[
              Radio<int>(
                value: 2,
                groupValue: groupValue,
              ),
              Text(
                'Half Furnished',
                style: TextStyle(fontSize: 18.0),
              ),
            ],
          ),
        ),
        Container(
          child: Row(
            children: <Widget>[
             Radio<int>(
  value: 3,
  groupValue: groupValue,
  activeColor: const Color.fromARGB(255, 113, 185, 244),
  onChanged: (int? e) {
    if (e != null) {
      something(e);
    }
  },
),

              Text(
                'Not Furnished',
                style: TextStyle(fontSize: 18.0),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void something(int e) {
    setState(() {
      if (e == 1) {
        groupValue = 1;
        String apartment = 'Fully Furnished';
        _farnistatus = apartment;
      }
      if (e == 2) {
        groupValue = 2;
        String apartment = 'Half Furnished';
        _farnistatus = apartment;
      }
      if (e == 3) {
        groupValue = 3;
        String apartment = 'Not Furnished';
        _farnistatus = apartment;
      }
    });
  }
}

class Thirdpage extends StatefulWidget {
  @override
  _ThirdpageState createState() => _ThirdpageState();
}

class _ThirdpageState extends State<Thirdpage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Post Your Rental Home"),
        backgroundColor: Colors.blue[700],
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Finalfm(), // your final form widget
    );
  }
}




class Finalfm extends StatefulWidget {
  final Map<String, dynamic>? HouseFormData;

  const Finalfm({super.key, this.HouseFormData});

  @override
  _FinalfmState createState() => _FinalfmState();
}




class _FinalfmState extends State<Finalfm> {

  final _formKey2 = GlobalKey<FormState>();

  // Form fields
  String? _detail;
  String? _beds;
  String? _bath;
  String? _buildup;
  String? _deposit;
  String? _monthly;
  String? _farnistatus;
  String? _propert;
  String? _preferedType;
  String? _locality;
  String? _city;
  String? _state;
  String? _address;
  String? _pincod;
  String? _hono;
  List<String> _filters = [];

  // Tenant checkboxes
  bool stdVal = false;
  bool baVal = false;
  bool boyVal = false;
  bool girlVal = false;
  bool anyVal = false;

  // Mock user reference
  final user = FirebaseAuth.instance.currentUser;


  @override
  void initState() {
    super.initState();
    // Load previousData if available
     userReference = FirebaseAuth.instance.currentUser?.uid ?? "unknownUser";
    if (widget.HouseFormData != null) {
      _propertyName = widget.HouseFormData!['propertyName'];
      _buildup = widget.HouseFormData!['buildup'];
      _monthly = widget.HouseFormData!['monthly'];
      _deposit = widget.HouseFormData!['deposit'];
      _farnistatus = widget.HouseFormData!['farnistatus'];
      _propert = widget.HouseFormData!['propertyType'];
      _locality = widget.HouseFormData!['locality'];
      _city = widget.HouseFormData!['city'];
      _state = widget.HouseFormData!['state'];
      _address = widget.HouseFormData!['address'];
      _pincod = widget.HouseFormData!['pincode'];
      _hono = widget.HouseFormData!['houseNo'];
    }
  }

  // ---------------- CREATE RECORD ----------------
  Future<void> createRecord() async {
    var address = {
      'locality': _locality ?? '',
      'city': _city ?? '',
      'state': _state ?? '',
      'society': _address ?? '',
      'pincode': _pincod ?? '',
      'houseNo': _hono ?? ''
    };

    var overview = {
      'bathroom': _bath ?? '',
      'room': _beds ?? '',
      'furnishingStatus': _farnistatus ?? '',
      'propertyType': _propert ?? '',
      'preferedType': _preferedType
    };

    List<String> uploadedImages = []; // Placeholder for images
    List<String> uploadedVideos = []; // Placeholder for videos
    List<String> houseImages =
    uploadedImages.isNotEmpty
        ? uploadedImages
        : [defaultHouseImage];

List<String> houseVideos =
    uploadedVideos.isNotEmpty
        ? uploadedVideos
        : [];


   final ref = await FirebaseFirestore.instance.collection("houses").add({

  // ---------------- PROPERTY LISTING FEATURES ----------------
  'propertyName': _propertyName ?? 'House',
  'propertyDesc': _detail ?? '',
  'propertyCity': _city ?? '',
  'propertyLocation': _locality ?? '',
  'propertyPrice': int.tryParse(_monthly ?? '0') ?? 0,
  'imageUrl': uploadedImages.isNotEmpty
      ? uploadedImages.first
      : 'https://picsum.photos/400/300',

  'isFeatured': false,
  'isTrending': false,
  'available': true,
  'status': 'Available',
  'favourite': 0,

  // ---------------- HOUSE DETAILS ----------------
  'address': {
    'houseNo': _hono ?? '',
    'locality': _locality ?? '',
    'society': _address ?? '', // ✅ FIXED
    'city': _city ?? '',
    'state': _state ?? '',
    'pincode': _pincod ?? '',
  },

  'overview': {
    'room': _beds ?? '',
      'bathroom': _bath ?? '',
    'builtUpArea': int.tryParse(_buildup ?? '0') ?? 0,
    'furnishingStatus': _farnistatus ?? '',
    'preferredType': _preferedType ?? '',
    'propertyType': _propert ?? '',
    'depositAmount': int.tryParse(_deposit ?? '0') ?? 0,
    'description': _detail ?? '',
  },

  'facilities': _filters,

  'media': {
    'houseImages': uploadedImages,
    'houseVideos': uploadedVideos,
  },

  // ---------------- OWNERSHIP ----------------
  'ownerId': userReference,

  // ---------------- METADATA ----------------
  'createdAt': FieldValue.serverTimestamp(),
  'updatedAt': FieldValue.serverTimestamp(),
});

    Fluttertoast.showToast(msg: 'House Ad Posted Successfully');
    Navigator.pop(context);
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => SearchPage()));
  }

  bool validateAndSave() {
    final form = _formKey2.currentState;
    if (form != null && form.validate()) {
      form.save();

      // Determine tenant type
      if (stdVal) _preferedType = "Students";
      if (baVal) _preferedType = "Bachelors";
      if (boyVal) _preferedType = "Boys Only";
      if (girlVal) _preferedType = "Girls Only";
      if (anyVal) _preferedType = "Anyone";

      createRecord();
      return true;
    }
    return false;
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Property Details")),
      body: Form(
        key: _formKey2,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              TextFormField(
                initialValue: _detail,
                maxLines: 2,
                decoration: InputDecoration(
                    labelText: "Description", hintText: "Describe your property"),
                onSaved: (val) => _detail = val,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Required" : null,
              ),
              TextFormField(
                initialValue: _beds,
                decoration: InputDecoration(hintText: "No. of Bedrooms"),
                keyboardType: TextInputType.number,
                onSaved: (val) => _beds = val,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Required" : null,
              ),
              TextFormField(
                initialValue: _bath,
                decoration: InputDecoration(hintText: "No. of Bathrooms"),
                keyboardType: TextInputType.number,
                onSaved: (val) => _bath = val,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Required" : null,
              ),
              SizedBox(height: 20),
              Column(
                children: [
                  CheckboxListTile(
                    title: Text("Students"),
                    value: stdVal,
                    onChanged: (v) => setState(() => stdVal = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text("Bachelors"),
                    value: baVal,
                    onChanged: (v) => setState(() => baVal = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text("Boys Only"),
                    value: boyVal,
                    onChanged: (v) => setState(() => boyVal = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text("Girls Only"),
                    value: girlVal,
                    onChanged: (v) => setState(() => girlVal = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text("Anyone"),
                    value: anyVal,
                    onChanged: (v) => setState(() => anyVal = v ?? false),
                  ),
                ],
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: validateAndSave,
                child: Text("Save Property Info"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

