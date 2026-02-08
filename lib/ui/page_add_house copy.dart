// Dart imports
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:async';
import 'dart:core';
import 'package:video_player/video_player.dart';
import 'package:home_rent/utils/file_upload.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:home_rent/ui/page_search.dart';
import 'package:home_rent/ui/upload_page.dart';
// Flutter importsa
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fluttertoast/fluttertoast.dart';

// Firebase imports
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Third-party imports
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

// Local project imports
import 'package:home_rent/model/models.dart';
import 'package:home_rent/model/house.dart';
import 'package:home_rent/model/address.dart';
import 'package:home_rent/ui/page_home.dart';
import 'package:home_rent/ui/property_details_form.dart';
import 'package:home_rent/ui/page_house_detail.dart';
import 'package:home_rent/ui/page_add_media.dart';
import 'package:home_rent/ui/OwnerPaymentPage.dart';

// ---------------- GLOBAL VARIABLES ----------------
List<String> _filters = [];
List<String> imageDataPath = [];

String? _locality, _city, _state, _address, _pincod, _hono;
String? _buildup,_transactionType, _monthly, _propertyName,_deposit;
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

  final String? transactionType;
  
  AddHouse({Key? key, this.docRef, this.ownerRef, this.transactionType,}) : super(key: key);
  // Named parameter constructor


  @override
  State<AddHouse> createState() => AddHouseState();
}


class AddHouseState extends State<AddHouse> {
  
  late String? ownerRef;
  late String? transactionType;
  @override
  void initState() {
    super.initState();
    ownerRef = widget.ownerRef; // access the ownerRef from the widget
    transactionType = widget.transactionType;
    print('Inte called with transactionType = ${widget.transactionType}');
    
  }
@override
Widget build(BuildContext context) {
  // Determine the title based on transactionType
  String appBarTitle;
  if (transactionType != null) {
    final type = transactionType!.toUpperCase();
    if (type == 'SELL') {
      appBarTitle = 'Post Your Sell Property';
    } else if (type == 'RENT') {
      appBarTitle = 'Post Your Rental Property';
    } else {
      appBarTitle = 'Post Your Properties';
    }
  } else {
    appBarTitle = 'Post Your Properties';
  }

  return Scaffold(
    resizeToAvoidBottomInset: true,
    appBar: AppBar(
      backgroundColor: Colors.blue[700],
      title: Text(appBarTitle),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: Wall(ownerRef: ownerRef, transactionType: transactionType),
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
  final String? transactionType;
  


  Wall({Key? key, this.ownerRef,this.transactionType}) : super(key: key);


  @override
  _WallState createState() => _WallState();
}

class _WallState extends State<Wall> {


  @override
  void initState() {
    super.initState();
    _transactionType = widget.transactionType; // assign the passed value
    print('Wall initState: transactionType = $_transactionType'); // check
  }
  final _formKey = GlobalKey<FormState>();

 final List<String> regions = [
  'Addis Ababa (Chartered City)',
  'Dire Dawa (Chartered City)',
  'Tigray',
  'Afar',
  'Amhara',
  'Oromia',
  'Somali',
  'Benishangul-Gumuz',
  'Gambela',
  'Harari',
  'SNNPR',
  'Sidama',
  'South West Ethiopia Peoples Region',
  'Central Ethiopia Region',
];

  final List<String> propertyTypes = [
  'House',
  'Apartment',
  'Room',
  'Studio',
  'Villa',
  'RealEstate',
  'Shop',
  'Office',
  'Commercial shops',
   'Car',
   'Motorbike',
   'Bicycles',
   'Excavators',
   'Generators',
   'Water pumps',
   'Warehouses',
   'TrucksVans',
  'BoatsYachts',

  'Wedding accessories',
  'Cameras video equipment',
  'Sound systems / lighting',
];

 
  List<String> citiesList = [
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
  "Werota", ];

  // ADD THESE
  String? _propertyName;
  String? _locality;
  String? _city;
  String? _state;
  String? _address; // society
  String? _pincod;
  String? _hono;
  int? _videoPrice;
   String? _transactionType;

bool validateAndSave() {
  final form = _formKey.currentState;

  // ✅ Safety check
  if (form == null) return false;

  // ✅ Validate form
  if (!form.validate()) return false;

  // ✅ Save form fields (this fills _city, _locality, etc.)
  form.save();

  // ✅ Build full HouseFormData (no missing fields)
  final houseData = HouseFormData(
    propertyName: (_propertyName != null && _propertyName!.isNotEmpty)
        ? _propertyName!
        : 'Unnamed Property',

    propertyType: _propertyName ?? "",

    address: Address(
      city: _city ?? "",
      houseNo: _hono ?? "",
      locality: _locality ?? "",
      society: _address ?? "",
      state: _state ?? "",
      pincode: _pincod ?? "",
    ),
  );





  // ✅ Navigate ONLY once, with complete data
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Secondpage(
        houseData: houseData,
        videoPrice: _videoPrice ?? 69, // ✅ Pass the video price here (or calculate based on type)
        transactionType: widget.transactionType ?? "Unknown", // ✅ Pass transaction type as well
   
      ),
    ),
  );

  return true;
}


 @override
  Widget build(BuildContext context) {
  
 final transactionType = widget.transactionType ?? "Unknown";
 final Map<String, int> videoPrices = {
  'House': 50,
  'Apartment': 52,
  'Room': 57,
  'Studio': 55,
  'Villa': 65,
  'RealEstate':67,
  'Shop': 54,
  'Office': 46,
  'Commercial shops': 76,
  'Car': 23,
  'Motorbike': 24,
  'Bicycles': 42,
  'Excavators': 23,
  'Generators': 54,
  'Water pumps': 45,
  'Warehouses': 34,
  'TrucksVans': 65,
  'BoatsYachts': 34,
  'Wedding accessories': 33,
  'Cameras video equipment': 65,
  'Sound systems / lighting': 60,
};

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
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    
                    /// ---------------- PROPERTY NAME ----------------
                    DropdownButtonFormField<String>(
                      isExpanded: true, // Prevent overflow
                      decoration: InputDecoration(
                        labelText: 'Property Name',
                        hintText: 'Select property type',
                        prefixIcon: const Icon(Icons.home),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: propertyTypes
                          .map((type) => DropdownMenuItem<String>(
                                value: type,
                                child: Text(
                                  type,
                                  overflow: TextOverflow.ellipsis, // Prevent overflow
                                ),
                              ))
                          .toList(),
                      value: _propertyName,
                      onChanged: (value) {
                        setState(() {
                          _propertyName = value; 
                          if (value != null && videoPrices.containsKey(value)) {
                            _videoPrice = videoPrices[value]!; 
                          } else {
                            _videoPrice = 0; 
                          }
                        });
                      },
                      onSaved: (value) => _propertyName = value,
                      validator: (value) =>
                          value == null ? 'Property Type is required' : null,
                    ),
                    const SizedBox(height: 20),

                    /// ---------------- ADDRESS TITLE ----------------
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.my_location,
                          size: 30.0,
                          color: Colors.blue[400],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(0, 0, 0, 3),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color.fromARGB(255, 67, 138, 197),
                                  width: 3.0,
                                ),
                              ),
                            ),
                            child: Text(
                              'ADDRESS',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black.withOpacity(0.7),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    /// ---------------- CITY ----------------
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'City',
                        hintText: 'Select city',
                        prefixIcon: const Icon(Icons.location_city),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: citiesList
                          .toSet()
                          .map((city) => DropdownMenuItem<String>(
                                value: city,
                                child: Text(
                                  city,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      value: _city,
                      onChanged: (value) {
                        setState(() {
                          _city = value;
                        });
                      },
                      onSaved: (value) => _city = value,
                      validator: (value) =>
                          (value == null || value.isEmpty)
                              ? 'City is required'
                              : null,
                    ),
                    const SizedBox(height: 15),

                    /// ---------------- LOCALITY ----------------
                    TextFormField(
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Locality/Society Name',
                        hintText: 'e.g. Piassa, Mexico, Urael, Hayat, CMC...',
                        prefixIcon: const Icon(Icons.map),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onSaved: (value) => _locality = value,
                      validator: (value) =>
                          (value?.isEmpty ?? true)
                              ? 'Locality is required'
                              : null,
                    ),
                    const SizedBox(height: 15),

                    /// ---------------- STATE ----------------
               
                  
                  DropdownButtonFormField<String>(
  isExpanded: true, // 🔥 THIS IS IMPORTANT
  decoration: InputDecoration(
    labelText: 'State / Region',
    prefixIcon: const Icon(Icons.flag),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
  value: _state,
  items: regions.map((region) {
    return DropdownMenuItem<String>(
      value: region,
      child: Text(
        region,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }).toList(),
  onChanged: (value) {
    setState(() {
      _state = value;
    });
  },
  onSaved: (value) => _state = value,
  validator: (value) =>
      value == null ? 'State is required' : null,
),

                    /// ---------------- SOCIETY / WOREDA ----------------
                    TextFormField(
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: "Woreda / District",
                        prefixIcon: const Icon(Icons.apartment),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 15
                        ),
                      ),
                      onSaved: (value) => _address = value,
                      validator: (value) =>
                          (value?.isEmpty ?? true)
                              ? 'Woreda name is required'
                              : null,
                    ),
                    const SizedBox(height: 15),

                    /// ---------------- PHONE NO ----------------
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Phone No',
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                      onSaved: (value) => _pincod = value,
                      validator: (value) =>
                          (value?.isEmpty ?? true)
                              ? 'Phone number is required'
                              : null,
                    ),
                    const SizedBox(height: 25),

                    /// ---------------- NEXT BUTTON ----------------
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          final form = _formKey.currentState;
                          if (form == null) return;
                          if (!form.validate()) return;
                          form.save();

                          final category = mapTypeToCategory(_propertyName ?? "");

                          final houseData = HouseFormData(
                            propertyName: _propertyName!,
                            propertyType: _propertyName!,
                            propertyCategory: category,
                            address: Address(
                              city: _city ?? "",
                              locality: _locality ?? "",
                              state: _state ?? "",
                              society: _address ?? "",
                              houseNo: _hono ?? "",
                              pincode: _pincod ?? "",
                            ),
                            room: 0,
                            bathroom: 0,
                            builtUpArea: 120,
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PropertyDetailsForm(
                                houseData: houseData,
                                videoPrice: _videoPrice ?? 61,
                                transactionType: _transactionType ?? "kk",
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 15),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(fontSize: 16),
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
  ),
);

  
  }


}


class Secondpage extends StatefulWidget {
  final HouseFormData houseData;
  final int videoPrice;
  final String? transactionType;

  const Secondpage({Key? key, required this.houseData, required this.videoPrice, this.transactionType}) : super(key: key);
 

  @override
  _SecondpageState createState() => _SecondpageState();
}

class _SecondpageState extends State<Secondpage> {

   String? _transactionType;

  @override
  void initState() {
    super.initState();
    _transactionType = widget.transactionType; // assign the passed value
    print('secondstState: transactionType = $_transactionType'); // check
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Postkkkk Your Rental Properties"),
        backgroundColor: Colors.blue[700],
        leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, false)),
      ),
      body: Builder(
  builder: (context) {
    print('Inte called with transactionType = ${widget.transactionType}');
    return Inte(
      houseData: widget.houseData,
      videoPrice: widget.videoPrice,
      transactionType: widget.transactionType,
    );
  },
),
    );
  }
}

class Inte extends StatefulWidget {
  final HouseFormData houseData;
  final int videoPrice;
  final String? transactionType;

  const Inte({Key? key, required this.houseData, required this.videoPrice, required this.transactionType}) : super(key: key);

  @override
  State<Inte> createState() => _InteState();
}

class _InteState extends State<Inte> {

   
  final _formKey1 = GlobalKey<FormState>();
  
int? _room;
int? _bathroom;
  // Page One fields
  late String? _propertyName;
  late String? _locality;
  late String? _city;
  late String? _state;
  late String? _address; // society
  late String? _pincod;
  late String? _hono;
  
  // Page Two fields
  String? _propert;
  String? _farnistatus;
  String? _buildup;
  String? _monthly;
  String? _deposit;
  List<String> _filter = [];
  String? _transactionType;

  @override
  void initState() {
    super.initState();

    
  _transactionType = widget.transactionType; // assign the passed value
  
  
    // Pre-fill fields
    _propertyName = widget.houseData.propertyName;
    _locality = widget.houseData.address.locality;
    _city = widget.houseData.address.city;
    _transactionType = widget.transactionType;
    _state = widget.houseData.address.state;
    _address = widget.houseData.address.society;
    _hono = widget.houseData.address.houseNo;
    _pincod = widget.houseData.address.pincode;

    _propert = widget.houseData.propertyType;
    _farnistatus = widget.houseData.furnishingStatus;

    _buildup = widget.houseData.builtUpArea?.toString();
    _monthly = widget.houseData.propertyPrice?.toString();
    _deposit = widget.houseData.depositAmount?.toString();

    _filter = widget.houseData.facilities ?? [];
    print('AddHouse: transactionType = $_transactionType'); 
  }

  bool validateAndSave() {
    final form = _formKey1.currentState;
    if (form != null && form.validate()) {
      form.save();

      final updatedHouseData = HouseFormData(
        id: widget.houseData.id,
    
        address: Address(
          city: _city ?? "",
          houseNo: _hono ?? "",
          locality: _locality ?? "",
          society: _address ?? "",
          state: _state ?? "",
          pincode: _pincod ?? "",
        ),


        brand: widget.houseData.brand,           // keep original
  modelYear: widget.houseData.modelYear,   // keep original
  fuelType: widget.houseData.fuelType,
  transmission: widget.houseData.transmission,
  mileage: widget.houseData.mileage,
  color: widget.houseData.color,
  condition: widget.houseData.condition,
  price: widget.houseData.price,
  powerCapacity: widget.houseData.powerCapacity,
        propertyName: _propertyName ?? widget.houseData.propertyName,
        propertyCity: _city ?? widget.houseData.propertyCity,
        propertyLocation:
            "${_locality ?? widget.houseData.address.locality}, ${_city ?? widget.houseData.address.city}",
        propertyDesc: widget.houseData.propertyDesc,
        propertyType: _propert ?? widget.houseData.propertyType,
        furnishingStatus: _farnistatus ?? widget.houseData.furnishingStatus,
        preferredType: widget.houseData.preferredType,
        available: widget.houseData.available,
        status: widget.houseData.status,
        builtUpArea: int.tryParse(_buildup ?? '') ?? widget.houseData.builtUpArea,
        propertyPrice: int.tryParse(_monthly ?? '') ?? widget.houseData.propertyPrice,
        depositAmount: int.tryParse(_deposit ?? '') ?? widget.houseData.depositAmount,
         room: _room ?? widget.houseData.room,
        bathroom: _bathroom ?? widget.houseData.bathroom,

        description: widget.houseData.description,
        ownerId: widget.houseData.ownerId,
        isFeatured: widget.houseData.isFeatured,
        isTrending: widget.houseData.isTrending,
        favourite: widget.houseData.favourite,
        imageUrl: widget.houseData.imageUrl,
        createdAt: widget.houseData.createdAt,
        updatedAt: DateTime.now(),
        facilities: _filter.isNotEmpty ? _filter : widget.houseData.facilities,
        houseImages: widget.houseData.houseImages,
        houseVideos: widget.houseData.houseVideos,
     
        
      // ===== EQUIPMENT (ADDED) =====
      equipmentBrand: widget.houseData.equipmentBrand,
      equipmentModel: widget.houseData.equipmentModel,
      
      equipmentCondition: widget.houseData.equipmentCondition,
      deliveryAvailable: widget.houseData.deliveryAvailable,
 // ===== EVENT (ADDED) =====
      capacity: widget.houseData.capacity,
      rentalDuration: widget.houseData.rentalDuration,
      deliveryAvailableEvent:
          widget.houseData.deliveryAvailableEvent,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Thirdpage(
            houseData: updatedHouseData,
            buildup: _buildup,
            monthly: _monthly,
            deposit: _deposit,
            facilities: _filter,
           videoPrice: widget.videoPrice, // ✅ pass the price
            transactionType: _transactionType ?? "Unknown",
          ),
        ),
      );

      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
  
  
   return Form(
  key: _formKey1,
  child: Scaffold(
    appBar: AppBar(
      title: const Text("Property Details"),
      backgroundColor: Colors.blue[700],
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'PROPERTY DETAILS',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          // Property Type & Furnishing
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: MyPropertyOptions(
                onChanged: (property, furnish) {
                  _propert = property;
                  _farnistatus = furnish;
                },
              ),
            ),
          ),
          const SizedBox(height: 15),

          // Facilities
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: FacilitiesFilter(
                onChanged: (facilities) {
                  _filter = facilities;
                },
              ),
            ),
          ),
          const SizedBox(height: 15),

          // Monthly Rent
          TextFormField(
            decoration: InputDecoration(
              labelText: 'Monthly Rent',
              hintText: 'Enter monthly rent',
              prefixIcon: const Icon(Icons.money),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            keyboardType: TextInputType.number,
            initialValue: _monthly,
            onSaved: (v) => _monthly = v,
            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 25),

          // Next Button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: validateAndSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text(
                'Next',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

 
 
  }
}















class MyPropertyOptions extends StatefulWidget {
  final void Function(String property, String furnish)? onChanged;

  const MyPropertyOptions({Key? key, this.onChanged}) : super(key: key);

  @override
  _MyPropertyOptionsState createState() => _MyPropertyOptionsState();
}

class _MyPropertyOptionsState extends State<MyPropertyOptions> {
  int _value = 0; // tracks which chip is selected
  String? _propert;
  String? _furnish;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: Wrap(
          spacing: 5,
          
        ),
      ),
    );
  }
}





class MediaUploadPage extends StatefulWidget {
  final Map<String, dynamic> houseFormData;
 final int videoPrice;
 final String? transactionType;
  const MediaUploadPage({Key? key, required this.houseFormData, required this.videoPrice, this.transactionType}) : super(key: key);

  @override
  _MediaUploadPageState createState() => _MediaUploadPageState();
}

class _MediaUploadPageState extends State<MediaUploadPage> {
  List<XFile> selectedImages = [];
  List<XFile> selectedVideos = [];
  bool isUploading = false;
String uploadingFileName = '';
double uploadProgress = 0.0;
  final ImagePicker _picker = ImagePicker();

  // ---------------- PICK FILES ----------------
  Future<void> pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() => selectedImages.addAll(images));
    }
  }



// Example for pickVideos function
Future<void> pickVideos() async {
  final List<XFile>? videos = await ImagePicker().pickMultiVideo();

  if (videos == null || videos.isEmpty) return;

  for (final video in videos) {
    final controller =
        VideoPlayerController.file(File(video.path));

    await controller.initialize();
    final duration = controller.value.duration;

    if (duration.inSeconds > 30) {
      // 🚫 Reject and inform user
      Fluttertoast.showToast(
        msg: "Videos longer than 30 seconds are not allowed.",
        toastLength: Toast.LENGTH_LONG,
      );

      await controller.dispose();
      continue; // ⛔ Do NOT add, stay on same page
    }

    // ✅ Acceptable video
    setState(() {
      selectedVideos.add(video);
    });

    await controller.dispose();
  }
}

  // ---------------- UPLOAD FILES ----------------
 
  // ---------------- UPLOAD AND PROCEED ----------------
  // new uploader class



Future<void> createRecord({
  required List<String> uploadedImages,
  required List<String> uploadedVideos,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  final userId = user?.uid ?? 'unknownUser';

  // ---------------- IMAGE & VIDEO METADATA ----------------
  List<Map<String, dynamic>> imageMetadata = uploadedImages.map((url) {
    return {
      'url': url,
      'name': url.split('/').last,
      'type': 'image',
      'ownerId': userId,
    };
  }).toList();

  List<Map<String, dynamic>> videoMetadata = uploadedVideos.map((url) {
    return {
      'url': url,
      'name': url.split('/').last,
      'type': 'video',
      'ownerId': userId,
    };
  }).toList();

  int toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}


  // --------------
  //
  //-- SAVE TO FIRESTORE ----------------
  await FirebaseFirestore.instance.collection("houses").add({
    'propertyName': widget.houseFormData['propertyName']?? '',
    
    'propertyDesc': widget.houseFormData['description'] ?? '',
    'propertyCity': widget.houseFormData['city'] ?? '',
    'propertyLocation': widget.houseFormData['locality'] ?? '',
    'propertyPrice': toInt(widget.houseFormData['deposit']),
    'imageUrl': imageMetadata.isNotEmpty
        ? imageMetadata.first['url']
        : '',
    'isFeatured': false,
    'isTrending': false,
    'available': true,
    'status': 'Available',
    'favourite': 0,
    'address': {
      'houseNo': widget.houseFormData['houseNo'] ?? '',
      'locality': widget.houseFormData['locality'] ?? '',
      'society': widget.houseFormData['address'] ?? '',
      'city': widget.houseFormData['city'] ?? '',
      'state': widget.houseFormData['state'] ?? '',
      'pincode': widget.houseFormData['pincode'] ?? '',
    },
    'overview': {
  // --- Real Estate ---
  'room': widget.houseFormData['beds'] ?? '',
  'bathroom': widget.houseFormData['bath'] ?? '',
 'builtUpArea': toInt(widget.houseFormData['buildup']),
  'depositAmount': toInt(widget.houseFormData['deposit']),
  'description': widget.houseFormData['description'] ?? '',
  'farnistatus': widget.houseFormData['furnishingStatus'] ?? '',
  'preferredType': widget.houseFormData['preferedType'] ?? '',
  'propertyType': widget.houseFormData['propertyType'] ?? '',
  'propertyName': widget.houseFormData['propertyName'] ?? '',

  // --- Vehicle ---
  'Brand': widget.houseFormData['brand'] ?? '',
  'Model Year': widget.houseFormData['modelYear'] ?? '',
  'Fuel Type': widget.houseFormData['fuelType'] ?? '',
  'Transmission': widget.houseFormData['transmission'] ?? '',
  'Mileage': widget.houseFormData['mileage'] ?? '',
  'Color': widget.houseFormData['color'] ?? '',
  'Condition': widget.houseFormData['condition'] ?? '',
  'Price': toInt(widget.houseFormData['price']),


  
    // --- Equipment (UNCHANGED) ---
    'Power / Capacity': widget.houseFormData['powerCapacity'] ?? '',
    'Delivery Available': widget.houseFormData['deliveryAvailable'] ?? '',
    'Equipment Brand': widget.houseFormData['equipmentBrand'] ?? '',
    'Equipment Model': widget.houseFormData['equipmentModel'] ?? '',
    'Equipment Condition': widget.houseFormData['equipmentCondition'] ?? '',

    // --- Event (UNCHANGED) ---
    'Capacity': widget.houseFormData['capacity'] ?? '',
    'Rental Duration': widget.houseFormData['rentalDuration'] ?? '',
    'Delivery Available Event':
        widget.houseFormData['deliveryAvailableEvent'] ?? '',

  
},
    'facilities': widget.houseFormData['facilities'] ?? [],
    'media': {
      'houseImages': imageMetadata,
      'houseVideos': videoMetadata,
    },
    'transactionType': widget.transactionType ?? 'Unknown',
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Fluttertoast.showToast(msg: 'Properties Posted Successfully');

  Navigator.pop(context);
  Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => SearchPage()));
}




Future<List<String>> uploadFilesWithProgress(List<XFile> files) async {
  List<String> uploadedUrls = [];
  final storage = FirebaseStorage.instance;

  for (final xfile in files) {
    uploadingFileName = xfile.name;
    uploadProgress = 0;
    setState(() {}); // update UI

    final ref = storage.ref(
  'temp/${DateTime.now().millisecondsSinceEpoch}_${xfile.name}',
);


    final uploadTask = ref.putFile(File(xfile.path));

    // Sequentially listen to snapshot events
    await for (final snapshot in uploadTask.snapshotEvents) {
      setState(() {
        uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
      });
    }

    final snapshot = await uploadTask;
    final url = await snapshot.ref.getDownloadURL();
    uploadedUrls.add(url);
  }

  return uploadedUrls;
}



Future<void> uploadAndProceed() async {
  if (selectedImages.isEmpty && selectedVideos.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select at least 1 image or video')),
    );
    return;
  }

  setState(() => isUploading = true);

  try {
    // 1️⃣ Upload files first
    List<String> uploadedImages = await FileUploader.uploadFiles(selectedImages);
    List<String> uploadedVideos = await FileUploader.uploadFiles(selectedVideos);

    if (uploadedImages.isEmpty && uploadedVideos.isEmpty) {
      Fluttertoast.showToast(
          msg: 'No files uploaded. Please check your network and try again.');
      return;
    }

    // 2️⃣ Create initial Firestore record with pending payment
    DocumentReference houseRef = await FirebaseFirestore.instance
        .collection('houses')
        .add({
      'imageUrls': uploadedImages,
      'videoUrls': uploadedVideos,
      'status': 'Available',
      'paymentStatus': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
      // minimal initial info
    });

    // 3️⃣ Merge additional info (metadata, address, overview, media, etc.)
    await houseRef.set({
      'propertyName': widget.houseFormData['propertyName'] ?? '',
      'propertyDesc': widget.houseFormData['description'] ?? '',
      'propertyCity': widget.houseFormData['city'] ?? '',
      'propertyLocation': widget.houseFormData['locality'] ?? '',
      'propertyPrice': int.tryParse('${widget.houseFormData['monthly']}') ?? 0,
      'imageUrl': uploadedImages.isNotEmpty ? uploadedImages.first : '',
      'isFeatured': false,
      'isTrending': false,
      'available': true,
      'status': 'Available',
      'favourite': 0,
      'transactionType': widget.transactionType ?? 'Unknown',
      'address': {
        'houseNo': widget.houseFormData['houseNo'] ?? '',
        'locality': widget.houseFormData['locality'] ?? '',
        'society': widget.houseFormData['address'] ?? '',
        'city': widget.houseFormData['city'] ?? '',
        'state': widget.houseFormData['state'] ?? '',
        'pincode': widget.houseFormData['pincode'] ?? '',
      },
      'overview': {
        'room': widget.houseFormData['beds'] ?? '',
        'bathroom': widget.houseFormData['bath'] ?? '',
        'builtUpArea': int.tryParse('${widget.houseFormData['buildup']}') ?? 0,
        'depositAmount': int.tryParse('${widget.houseFormData['deposit']}') ?? 0,
        'description': widget.houseFormData['description'] ?? '',
        'farnistatus': widget.houseFormData['furnishingStatus'] ?? '',
        'preferredType': widget.houseFormData['preferedType'] ?? '',
        'propertyType': widget.houseFormData['propertyType'] ?? '',
        'propertyName': widget.houseFormData['propertyName'] ?? '',
        'Brand': widget.houseFormData['brand'] ?? '',
        'Model Year': widget.houseFormData['modelYear'] ?? '',
        'Fuel Type': widget.houseFormData['fuelType'] ?? '',
        'Transmission': widget.houseFormData['transmission'] ?? '',
        'Mileage': widget.houseFormData['mileage'] ?? '',
        'Color': widget.houseFormData['color'] ?? '',
        'Condition': widget.houseFormData['condition'] ?? '',
        'Price': int.tryParse('${widget.houseFormData['price']}') ?? 0,
        'Power / Capacity': widget.houseFormData['powerCapacity'] ?? '',
        'Delivery Available': widget.houseFormData['deliveryAvailable'] ?? '',
        'Equipment Brand': widget.houseFormData['equipmentBrand'] ?? '',
        'Equipment Model': widget.houseFormData['equipmentModel'] ?? '',
        'Equipment Condition': widget.houseFormData['equipmentCondition'] ?? '',
        'Capacity': widget.houseFormData['capacity'] ?? '',
        'Rental Duration': widget.houseFormData['rentalDuration'] ?? '',
       
        'Delivery Available Event':
            widget.houseFormData['deliveryAvailableEvent'] ?? '',
      },
      'facilities': widget.houseFormData['facilities'] ?? [],
      'media': {
        'houseImages': uploadedImages
            .map((url) => {
                  'url': url,
                  'name': url.split('/').last,
                  'type': 'image',
                  'ownerId': FirebaseAuth.instance.currentUser?.uid ?? 'unknownUser'
                })
            .toList(),
        'houseVideos': uploadedVideos
            .map((url) => {
                  'url': url,
                  'name': url.split('/').last,
                  'type': 'video',
                  'ownerId': FirebaseAuth.instance.currentUser?.uid ?? 'unknownUser'
                })
            .toList(),
      },
      'ownerId': FirebaseAuth.instance.currentUser?.uid ?? 'unknownUser',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)); // <-- MERGE instead of overwrite

    // 4️⃣ Navigate to payment page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerPaymentPage(
          videoPrice: widget.videoPrice,
          imageUrls: uploadedImages,
          videoUrls: uploadedVideos,
          houseFormData: widget.houseFormData,
          onPaymentSuccess: () async {
            // Update payment status only
            await houseRef.update({'paymentStatus': 'Paid'});

             Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => SearchPage()),
          (route) => false, // removes all previous routes
        );
          },
        ),
      ),
    );
  } catch (e) {
    Fluttertoast.showToast(msg: 'Error: $e');
  } finally {
    setState(() => isUploading = false);
  }
}


// IMAGE PICKER + VIDEO PICKER UI
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text("Upload Media")),

    body: Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView( // <-- Wrap Column in scroll view
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- IMAGES ---
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("Images", style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: selectedImages.length + 1, // +1 for "Add Image" card
                itemBuilder: (context, index) {
                  if (index == selectedImages.length) {
                    return GestureDetector(
                      onTap: isUploading ? null : pickImages,
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add_a_photo, size: 40, color: Colors.white70),
                      ),
                    );
                  }
                  final image = selectedImages[index];
                  return Stack(
                    children: [
                      Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(image.path), fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => selectedImages.removeAt(index)),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // --- VIDEOS ---
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("Videos", style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: selectedVideos.length + 1, // +1 for "Add Video" card
                itemBuilder: (context, index) {
                  if (index == selectedVideos.length) {
                    return GestureDetector(
                      onTap: isUploading ? null : pickVideos,
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add_to_photos, size: 40, color: Colors.white70),
                      ),
                    );
                  }
                  final video = selectedVideos[index];
                  return Stack(
                    children: [
                      Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Icon(Icons.play_arrow, size: 50, color: Colors.white),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => selectedVideos.removeAt(index)),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            video.name,
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // --- NEXT BUTTON / UPLOAD PROGRESS ---
            isUploading
                ? Column(
                    children: [
                      Text(
                        'Uploading $uploadingFileName',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${(uploadProgress * 100).toStringAsFixed(2)}%',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: uploadProgress,
                        minHeight: 6,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Please wait, upload in progress…',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selectedVideos.isEmpty ? null : uploadAndProceed,
                      child: const Text("Next"),
                    ),
                  ),
          ],
        ),
      ),
    ),
  );
}

}


// Replace this with your actual SearchPage widget





















class ActorFilterEntry {
  const ActorFilterEntry(this.name, this.code);
  final String name;
  final String code;
}



class FacilitiesFilter extends StatefulWidget {
  // Add a callback to notify parent of selected facilities
  final void Function(List<String> selectedFacilities)? onChanged;

  const FacilitiesFilter({Key? key, this.onChanged}) : super(key: key);

  @override
  State createState() => FacilitiesFilterState();
}

class FacilitiesFilterState extends State<FacilitiesFilter> {
  final List<ActorFilterEntry> _cast = <ActorFilterEntry>[
  
  ];

  // Store selected facilities
  final List<String> _filters = [];

  Iterable<Widget> get actorWidgets sync* {
    for (ActorFilterEntry actor in _cast) {
      yield Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
        child: FilterChip(
          label: Text(
            actor.name,
            style: const TextStyle(fontSize: 11.0),
          ),
          selected: _filters.contains(actor.name),
          onSelected: (bool value) {
            setState(() {
              if (value) {
                _filters.add(actor.name);
              } else {
                _filters.remove(actor.name);
              }

              // Notify parent about changes
              if (widget.onChanged != null) {
                widget.onChanged!(_filters);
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          children: actorWidgets.toList(),
        ),
        const SizedBox(height: 5),
        Text(
          'Selected: ${_filters.join(', ')}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

// A helper class you already have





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
  final HouseFormData houseData;
  final String? buildup;
  final String? monthly;
  final String? deposit;
  final List<String>? facilities;
  final String? transactionType;
  final int videoPrice;

  const Thirdpage({
    Key? key,
    required this.houseData,
    this.buildup,
    this.monthly,
    this.deposit,
    this.facilities,
    required this.videoPrice,
    this.transactionType,
  }) : super(key: key);

  @override
  _ThirdpageState createState() => _ThirdpageState();
}

class _ThirdpageState extends State<Thirdpage> {
  @override
  void initState() {
    super.initState();

    // ----------- DEBUG PRINT ----------- 
    print("===== Thirdpage Received Data =====");
    print("Property Name: ${widget.houseData.propertyName}");
    print("Locality: ${widget.houseData.address.locality}");
    print("City: ${widget.houseData.address.city}");
    print("State: ${widget.houseData.address.state}");
    print("Society: ${widget.houseData.address.society}");
    print("House No: ${widget.houseData.address.houseNo}");
    print("Pincode: ${widget.houseData.address.pincode}");
    print("Buildup: ${widget.buildup}");
    print("Monthly: ${widget.monthly}");
    print("Deposit: ${widget.deposit}");
    print("Facilities: ${widget.facilities}");
   
    print("Vehicle / Equipment fields:");
    print("Brand: ${widget.houseData.brand}");
    print("Model Year: ${widget.houseData.modelYear}");
    print("Fuel Type: ${widget.houseData.fuelType}");
    print("Transmission: ${widget.houseData.transmission}");
    print("Mileage: ${widget.houseData.mileage}");
    print("Color: ${widget.houseData.color}");
    print("Condition: ${widget.houseData.condition}");
    print("Price: ${widget.houseData.price}");
    print("Power / Capacity: ${widget.houseData.powerCapacity}");
    print("bedroom: ${widget.houseData.room}");
     print("bathroom: ${widget.houseData.bathroom}");
       print('thirdpage: transactionType : ${widget.transactionType}'); 
    print("=================================");
 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Post Your Rental Properties"),
        backgroundColor: Colors.blue[700],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Finalfm(
        houseData: widget.houseData,  // pass the full object
        buildup: widget.buildup,
        monthly: widget.monthly,
        deposit: widget.deposit,
        facilities: widget.facilities,
        videoPrice: widget.videoPrice, // ✅ pass the price
        transactionType: widget.transactionType,
      ),
    );
  }
}

/// Upload files to your PHP server (works for Mobile & Web)



Future<List<String>> uploadFiles(
  List<XFile> files,
  void Function(String fileName, double progress) onProgress,
) async {
  List<String> uploadedUrls = [];
  final storage = FirebaseStorage.instance;

  for (var file in files) {
    try {
      String fileName = path.basename(file.path);
      Reference ref = storage.ref().child('uploads/$fileName'); // folder in storage
      UploadTask uploadTask = ref.putFile(File(file.path));

      // Listen to progress
      uploadTask.snapshotEvents.listen((event) {
        double progress = (event.bytesTransferred / event.totalBytes) * 100;
        onProgress(fileName, progress); // send progress to UI
      });

      // Wait for upload to complete
      TaskSnapshot snapshot = await uploadTask;

      // Get download URL
      String downloadUrl = await snapshot.ref.getDownloadURL();
      uploadedUrls.add(downloadUrl);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Upload error for ${file.name}: $e');
    }
  }

  return uploadedUrls;
}

class Finalfm extends StatefulWidget {
  final HouseFormData houseData; // full object
  final String? buildup;
  final String? monthly;
  final String? deposit;
  final List<String>? facilities;
  final int videoPrice;

  final String? transactionType;
  const Finalfm({
    super.key,
    required this.houseData,
    this.buildup,
    this.monthly,
    this.deposit,
    this.facilities,
    this.videoPrice = 61, // default price if not passed
   required this.transactionType,
  });

  @override
  _FinalfmState createState() => _FinalfmState();
}

class _FinalfmState extends State<Finalfm> {

  
  final _formKey2 = GlobalKey<FormState>();
int ? _room;
int ? _bathroom;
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

  @override
  void initState() {
    super.initState();


   _transactionType = widget.transactionType; // Store transaction type in state
    _propertyName = widget.houseData.propertyName;
    _buildup = widget.buildup ?? widget.houseData.builtUpArea?.toString();
    _monthly = widget.monthly ?? widget.houseData.propertyPrice?.toString();
    _deposit = widget.deposit ?? widget.houseData.depositAmount?.toString();
    _farnistatus = widget.houseData.furnishingStatus;
    _propert = widget.houseData.propertyType;
    _locality = widget.houseData.address.locality;
    _city = widget.houseData.address.city;
    _state = widget.houseData.address.state;
    _address = widget.houseData.address.society;
    _pincod = widget.houseData.address.pincode;
    _hono = widget.houseData.address.houseNo;
    _filters = widget.facilities ?? widget.houseData.facilities ?? [];
    _detail = widget.houseData.description;
    _room = widget.houseData.room;
    _bathroom = widget.houseData.bathroom;
    

    // Debug print
    print("===== Finalfm Received Data =====");
    print("Property Name: $_propertyName");
    print("Locality: $_locality, City: $_city, State: $_state");
    print("Address / Society: $_address, House No: $_hono, Pincode: $_pincod");
    print("Buildup: $_buildup, Monthly: $_monthly, Deposit: $_deposit");
    print("Property Type: $_propert, Furnishing: $_farnistatus");
    print("Facilities: $_filters");
    print("Description: $_detail");
    
    print("Vehicle / Equipment fields:");
    print("Brand: ${widget.houseData.brand}");
    print("Model Year: ${widget.houseData.modelYear}");
    print("Fuel Type: ${widget.houseData.fuelType}");
    print("Transmission: ${widget.houseData.transmission}");
    print("Mileage: ${widget.houseData.mileage}");
    print("Color: ${widget.houseData.color}");
    print("Condition: ${widget.houseData.condition}");
    print("Price: ${widget.houseData.price}");
    print("Power / Capacity: ${widget.houseData.powerCapacity}");
   print("bathroom: ${widget.houseData.bathroom}");
   print("badroom: ${widget.houseData.room}");
  
    print("=================================");
  }

  bool validateAndSave() {
    final form = _formKey2.currentState;
    if (form != null && form.validate()) {
      form.save();

     

      // Build map for MediaUploadPage
      final houseFormData = {
        'propertyName': _propertyName,
        'locality': _locality,
        'city': _city,
        'state': _state,
        'society': _address,
        'pincode': _pincod,
        'houseNo': _hono,
        'propertyType': _propert,
        'furnishingStatus': _farnistatus,
        'facilities': _filters,
        'buildup': _buildup,
        'monthly': _monthly,
        'deposit': _deposit,
       'beds': _room,
        'bath': _bathroom,
        'description': _detail, 
        'preferedType': _preferedType,
        'brand': widget.houseData.brand,
        'modelYear': widget.houseData.modelYear,
        'fuelType': widget.houseData.fuelType,
        'transmission': widget.houseData.transmission,
        'mileage': widget.houseData.mileage,
        'color': widget.houseData.color,
        'condition': widget.houseData.condition,
        'price': widget.houseData.price,
        'powerCapacity': widget.houseData.powerCapacity,

        

  // ===== EQUIPMENT (ADDED) =====
  'equipmentBrand': widget.houseData.equipmentBrand,
  'equipmentModel': widget.houseData.equipmentModel,
  'equipmentCondition': widget.houseData.equipmentCondition,
 
  'deliveryAvailable': widget.houseData.deliveryAvailable,

  // ===== EVENT (ADDED) =====
  'capacity': widget.houseData.capacity,
  'rentalDuration': widget.houseData.rentalDuration,
  'deliveryAvailableEvent':
      widget.houseData.deliveryAvailableEvent,

 



      };

      print("===== Finalfm Form Data Map =====");
      houseFormData.forEach((key, value) => print("$key: $value"));
      print("=================================");

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MediaUploadPage(
            houseFormData: houseFormData,
            videoPrice: widget.videoPrice,
            transactionType: widget.transactionType,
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
      appBar: AppBar(title: const Text("Property Details")),
      body: Form(
        key: _formKey2,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Description field
              TextFormField(
                initialValue: _detail,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: "Description",
                    hintText: "Describe your property"),
                onSaved: (val) => _detail = val,
                validator: (val) =>
                    (val == null || val.isEmpty) ? "Required" : null,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: validateAndSave,
                child: const Text("Next"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
