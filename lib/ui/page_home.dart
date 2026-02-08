import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:home_rent/ui/page_contact_us.dart';
import 'package:home_rent/ui/page_login.dart';
import 'package:home_rent/ui/favourite_page.dart';
import 'package:home_rent/ui/page_contact_us.dart';

 import 'package:home_rent/ui/auto_image_slider.dart';

import 'package:home_rent/ui/page_profile.dart';
import 'package:home_rent/ui/terms_and_conditions_page.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:home_rent/utils/responsive_screen.dart';

import 'package:home_rent/model/house.dart';
import 'package:home_rent/ui/page_add_house.dart';
import 'package:home_rent/ui/house_detail.dart';
import 'package:home_rent/ui/page_custom_search.dart';
import 'package:home_rent/widgets/drawer.dart';
import 'package:home_rent/widgets/widgets.dart';
import 'package:home_rent/services/network_image.dart';
import 'package:home_rent/utils/utils.dart' as appUtils;



class SearchPage extends StatefulWidget {
  
  @override
  _SearchPageState createState() => _SearchPageState();
}
  
 

class _SearchPageState extends State<SearchPage> {
  int _selectedIndexBottomNav = 0; // 👈 add this
  final List<Widget> _pages = [
    ContactUsPage(),       // replace with your actual home widget
    SearchPage(),     // current search page or another widget
    TermsAndConditionsPage(),   // your settings widget
    ProfilePage(),    // your profile widget
  ];

 void _onBottomNavTapped(int index) {
   final user = FirebaseAuth.instance.currentUser; // current user
  final bool isLoggedIn = user != null;
  // ❤️ Favorites tab (index 1)
  if (index == 1 && !isLoggedIn) {
    Fluttertoast.showToast(msg: 'Login / Signup is required');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
    return;
  }

  // 💬 Chat / Contact Us tab (index 2)
  if (index == 2 && !isLoggedIn) {
    Fluttertoast.showToast(msg: 'Login / Signup is required');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
    return;
  }

  // 👤 Profile tab (index 3)
  if (index == 3 && !isLoggedIn) {
    Fluttertoast.showToast(msg: 'Login / Signup is required');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
    return;
  }

  // ✅ Allowed → switch tab
  setState(() {
    _selectedIndexBottomNav = index;
  });
}

  
  
  
  
  int _selectedTransactionType = 0; 
  String _selectedRentSell = "Rent"; // default to Rent
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
 late Screen size;
  int _selectedIndex = -1;
  String? _selectedCity;
List<HouseFormData> propertyTypeList = [];
int _selectedPropertyTypeIndex = -1;
String? _selectedPropertyType;
  final Color appBackgroundColor = appUtils.backgroundColor;
  

  List<HouseFormData> topList = [];
  List<HouseFormData> recentList = [];

// ADDED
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

IconData _iconForPropertyType(String type) {
  switch (type) {
    case 'House':
    case 'Apartment':
    case 'Villa':
    case 'Studio':
    case 'Room':
      return Icons.home;

    case 'Shop':
    case 'Office':
    case 'Commercial shops':
    case 'RealEstate':
      return Icons.store;

    case 'Car':
    case 'Motorbike':
    case 'Bicycles':
    case 'TrucksVans':
      return Icons.directions_car;

    case 'Excavators':
    case 'Generators':
    case 'Water pumps':
    case 'Warehouses':
      return Icons.agriculture;

    case 'BoatsYachts':
      return Icons.directions_boat;

    case 'Cameras video equipment':
      return Icons.videocam;

    case 'Sound systems / lighting':
      return Icons.speaker;

    case 'Wedding accessories':
      return Icons.celebration;

    default:
      return Icons.category;
  }
}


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

  late Image image1;
Set<String> favoriteHouseIds = {};

  @override
  void initState() {
    super.initState();
    image1 = Image.asset(
      "assets/drawer_design.png",
      gaplessPlayback: true,
    );

    _loadPropertiesFromFirebase();

  }



  // -------------------- FIREBASE FETCH --------------------
void _loadPropertiesFromFirebase({String transactionType = "Rent"}) async {
  try {
    // ---------------- TOP TRENDING ----------------
    QuerySnapshot featuredSnapshot = await FirebaseFirestore.instance
        .collection('houses')
        .where('isFeatured', isEqualTo: true)
        .where('paymentStatus', isEqualTo: 'Paid')
        .where('transactionType', isEqualTo: transactionType) // 🔹 filter
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();

    List<HouseFormData> featuredProperties = featuredSnapshot.docs.map((doc) {
      return HouseFormData.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
    }).toList();

    // ---------------- RECENTLY ADDED ----------------
    QuerySnapshot recentSnapshot = await FirebaseFirestore.instance
        .collection('houses')
        .where('isFeatured', isEqualTo: false)
        .where('paymentStatus', isEqualTo: 'Paid')
        .where('transactionType', isEqualTo: transactionType) // 🔹 filter
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();


    List<HouseFormData> recentProperties = recentSnapshot.docs.map((doc) {
      return HouseFormData.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
    }).toList();

    setState(() {
      topList = featuredProperties;
      recentList = recentProperties;
    });
  } catch (e) {
    print("Error loading properties: $e");
  }
}


void _filterProperties({String? type, String? city}) async {
  if (_selectedRentSell.isEmpty) return;

  try {
    Query query = FirebaseFirestore.instance
        .collection('houses')
        .where('transactionType', isEqualTo: _selectedRentSell) // Rent/Sell filter
        .orderBy('createdAt', descending: true);

    if (type != null && type.isNotEmpty) {
      query = query.where('propertyName', isEqualTo: type);
    }

    if (city != null && city.isNotEmpty) {
      query = query.where('address.city', isEqualTo: city);
    }

    QuerySnapshot snapshot = await query.get();

    List<HouseFormData> filteredList = snapshot.docs.map((doc) {
      return HouseFormData.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
    }).toList();

    setState(() {
      // Update the correct list based on what filters are applied
      if (type != null && city != null) {
        propertyTypeList = filteredList; // for both filters
      } else if (type != null) {
        propertyTypeList = filteredList;
      } else if (city != null) {
        recentList = filteredList;
      }
    });
  } catch (e) {
    print("Error filtering properties: $e");
  }
}





  // -------------------- FILTER BY CITY --------------------
// -------------------- FILTER BY CITY --------------------
void _filterPropertiesByCity(String city) async {
  if (_selectedRentSell.isEmpty) return; // safety

  _selectedCity = city;
  try {  
    QuerySnapshot citySnapshot = await FirebaseFirestore.instance
        .collection('houses')
        .where('address.city', isEqualTo: city)
        .where('transactionType', isEqualTo: _selectedRentSell) // 🔹 filter by Rent/Sell
        .orderBy('createdAt', descending: true)
        .get();

    recentList = citySnapshot.docs.map((doc) {
      var data = doc.data() as Map<String, dynamic>;
      return HouseFormData.fromMap(data, docId: doc.id);
    }).toList();

    setState(() {});
  } catch (e) {
    print("Error filtering properties by city: $e");
  }
}

  // -------------------- UI --------------------

// ADDED
void _filterPropertiesByType(String type) async {
  if (_selectedRentSell.isEmpty) return; // safety

  try {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('houses')
        .where('propertyName', isEqualTo: type)
        .where('transactionType', isEqualTo: _selectedRentSell) // 🔹 Rent/Sell filter
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();

    setState(() {
      propertyTypeList = snapshot.docs.map((doc) {
        return HouseFormData.fromMap(
          doc.data() as Map<String, dynamic>,
          docId: doc.id,
        );
      }).toList();
    });
  } catch (e) {
    print("Error filtering by property type: $e");
  }
}


@override
Widget build(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  final bool isLoggedIn = user != null;

  double statusBarHeight = MediaQuery.of(context).padding.top;
  size = Screen(MediaQuery.of(context).size);

  return Scaffold(
    key: _scaffoldKey,
    drawer: StreamBuilder<DocumentSnapshot>(
    stream: FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser?.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        // Loading
        return Drawer(
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final userData = snapshot.data!.data() as Map<String, dynamic>?;

      final imageUrl = userData?['photoURL'] ?? 'assets/icons/avatar.png';
      final name = userData?['name'] ?? 'Guest User';
      final email = userData?['email'] ?? '';

      return drawer(
        image1,
        context,
        imageUrl,
        name,
        email,
        FirebaseAuth.instance.currentUser?.uid,
      );
    },
  ),
    // IndexedStack body
    body: IndexedStack(
        index: _selectedIndexBottomNav,
        children: [
          // 🏠 Home
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _upperPart(), // your home content widget
          ),

         
        // ❤️ Favorites
if (isLoggedIn)
  FavouritePage(userId: user!.uid)
else
  Center(
    child: Text(
      'Login required to view favorites',
      style: TextStyle(fontSize: 16, color: Colors.grey),
    ),
  ),

          // 💬 Contact Us
          ContactUsPage(),

          // 👤 Profile
          ProfilePage(),
        ],
      ),



    // Bottom navigation bar
    bottomNavigationBar: Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BottomNavigationBar(
          currentIndex: _selectedIndexBottomNav,
          onTap: _onBottomNavTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: Colors.orange,
          unselectedItemColor: Colors.grey.shade600,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.message),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    ),
  );



}


Widget _upperPart() {
  // ---------------- DYNAMIC SECTION TITLE ----------------
  String sectionTitle;
  List<HouseFormData> listToShow;

  if (_selectedPropertyTypeIndex != -1 && _selectedCity != null) {
    // Both property type and city selected
    sectionTitle =
        "Properties: ${propertyTypes[_selectedPropertyTypeIndex]} in $_selectedCity";
    listToShow = propertyTypeList; // already filtered by type
  } else if (_selectedPropertyTypeIndex != -1) {
    // Only property type
    sectionTitle = "Properties: ${propertyTypes[_selectedPropertyTypeIndex]}";
    listToShow = propertyTypeList;
  } else if (_selectedCity != null) {
    // Only city
    sectionTitle = "Properties in $_selectedCity";
    listToShow = recentList; // city-filtered list
  } else {
    // Default
    sectionTitle = "Recently Added";
    listToShow = recentList;
  }

  return Column(
    children: [
      // ---------------- HEADER + POST CARD ----------------
      _headerWithPostCard(),

      // ---------------- CITY SELECTION BOX ----------------
      _upperBoxCard(),

      // ---------------- FILTERED / RECENT PROPERTIES ----------------
      if (listToShow.isNotEmpty) _sectionTitle(sectionTitle),
      if (listToShow.isNotEmpty) _propertyList(listToShow),

      // ---------------- TOP TRENDING ----------------
      _sectionTitle("Top Trending"),
      _propertyList(topList),
    ],
  );
}


Widget _headerWithPostCard() {
  return Column(
    children: [
      // ------------------- TITLE + SEARCH + RENT/SELL + PROPERTY TYPES -------------------
      Container(
       margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔹 TOP ROW (ET + TITLE + MENU)
           Row(
  children: [
    // Menu icon (LEFT)
    IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
    ),

    const SizedBox(width: 8),

    // Centered title
    Expanded(
      child: Center(
        child: const Text(
          "ET Rent Sell",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),

    const SizedBox(width: 8),

    // ET box (RIGHT)
    Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(115, 0, 255, 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Text(
          "ET",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    ),
  ],
),


            const SizedBox(height: 8),

            // 🔹 SEARCH BAR
            GestureDetector(
              onTap: () {
                // reset selection before search
                setState(() {
                  _selectedPropertyTypeIndex = -1;
                  _selectedPropertyType = null;
                });

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CustomSearchPage()),
                );
              },
              child: Hero(
                tag: 'searchHero',
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, size: 20, color: Colors.grey),
                      SizedBox(width: 8),
                      Text(
                        "Search… Location, property type, etc.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🔹 RENT / SELL TOGGLE
            Row(
              children: [
                Expanded(child: _buildRentSellButton("Rent")),
                const SizedBox(width: 10),
                Expanded(child: _buildRentSellButton("Sell")),
              ],
            ),

            const SizedBox(height: 12),

            // 🔹 PROPERTY TYPE ICONS
            SizedBox(
              height: 72,
              child: propertyTypes.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: propertyTypes.length,
                      itemBuilder: (context, index) {
                        final type = propertyTypes[index];
                        final isSelected = _selectedPropertyType == type;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                       child: GestureDetector(
  onTap: () {
    setState(() {
      _selectedPropertyType = type;
      _selectedPropertyTypeIndex = index;
    });
    _filterProperties(
      type: type,
      city: _selectedCity, // include selected city if any
    );
  },

                            child: Column(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.orange
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _iconForPropertyType(type),
                                    size: 20,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: 50,
                                  child: Text(
                                    type,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // ------------------- POST HOUSE CARD -------------------
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Post a New Property",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
             const AutoImageSlider(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 30,
                child: ElevatedButton(
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      Fluttertoast.showToast(msg: "Please login first");
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                      return;
                    }

                    final userDoc = await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .get();

                    String role = 'User';
                    if (userDoc.exists && userDoc.data()!['role'] != null) {
                      role = userDoc.data()!['role'];
                    }

                    if (role != 'Owner') {
                      bool? confirm = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => AlertDialog(
                          title: const Text("Role Change Required"),
                          content: const Text(
                              "You need to switch your role to Owner to post properties. Do you want to change your role?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text("Yes, Switch to Owner"),
                            ),
                          ],
                        ),
                      );
                      if (confirm != true) return;

                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({
                        'role': 'Owner',
                        'lastRoleChange': FieldValue.serverTimestamp(),
                      });

                      Fluttertoast.showToast(msg: "Role changed to Owner");
                    }

                    // 🔹 Rent/Sell selection popup
                    String? choice = await showDialog<String>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Select Transaction Type"),
                        content: const Text(
                            "Do you want to post this property for Rent or Sell?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, "Rent"),
                            child: const Text("Rent"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, "Sell"),
                            child: const Text("Sell"),
                          ),
                        ],
                      ),
                    );

                    if (choice == null) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddHouse(
                          docRef: user.uid,
                          ownerRef: user.uid,
                          transactionType: choice,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Post Property",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
  
  
    ],
  );
}


void _filterPropertiesByRentSell(String rentOrSell) {
  setState(() {
    _selectedRentSell = rentOrSell;
    _selectedPropertyTypeIndex = -1; // reset property type selection
    _selectedPropertyType = null;
    _selectedCity = null; // reset city filter
    _selectedIndex = -1;
  });

  _loadPropertiesFromFirebase(transactionType: rentOrSell);
}



// 🔹 RENT / SELL BUTTON BUILDER
Widget _buildRentSellButton(String label) {
  final bool isSelected = _selectedRentSell == label;

  // Set custom colors for Rent and Sell
  Color backgroundColor;
  Color textColor;

  if (label == "Rent") {
    backgroundColor = isSelected ? Colors.green : Colors.green.shade100;
    textColor = isSelected ? Colors.white : Colors.green.shade800;
  } else { // Sell
    backgroundColor = isSelected ? Colors.orange : Colors.orange.shade100;
    textColor = isSelected ? Colors.white : Colors.orange.shade800;
  }

  return GestureDetector(
    onTap: () {
      setState(() {
        _selectedRentSell = label;
      });
      _filterPropertiesByRentSell(label); // your filter function
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}
Card _upperBoxCard() {
  return Card(
    elevation: 4,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Section title
      
          // 🔹 Horizontal city chips
          SizedBox(
            height: 40,
            child: HorizontalList(
              children: List.generate(
                citiesList.length,
                (i) => _buildChoiceChip(i, citiesList[i]),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}



  Widget _searchWidget() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Icon(Icons.search, color: appUtils.colorCurve),
          const SizedBox(width: 8),
          const Text("Search by city, area or locality"),
        ],
      ),
    );
  }


Widget _postHouseCard() {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    elevation: 5,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🔹 TITLE
          const Text(
            "Post a New Property",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 IMAGE (BIGGER)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/post_house.png',
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 20),

          // 🔹 BUTTON (FULL WIDTH & TALLER)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
            
            
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user == null) {
                  Fluttertoast.showToast(msg: "Please login first");
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginPage()),
                  );
                  return;
                }

                // Fetch user role from Firestore
                final userDoc = await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get();

                String role = 'User';
                if (userDoc.exists &&
                    userDoc.data()!['role'] != null) {
                  role = userDoc.data()!['role'];
                }

                if (role != 'Owner') {
                  bool? confirm = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => AlertDialog(
                      title: const Text("Role Change Required"),
                      content: const Text(
                        "You need to switch your role to Owner to post properties. Do you want to change your role?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("Yes, Switch to Owner"),
                        ),
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .update({
                    'role': 'Owner',
                    'lastRoleChange':
                        FieldValue.serverTimestamp(),
                  });

                  Fluttertoast.showToast(
                      msg: "Role changed to Owner");
                }

                // Navigate to AddHouse page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddHouse(
                      docRef: user.uid,
                      ownerRef: user.uid,
                      transactionType:
                          _selectedTransactionType == 0
                              ? 'Rent'
                              : 'Sell',
                    ),
                  ),
                );
              },
             
             
              child: Text(
                _selectedTransactionType == 0
                    ? "Post Rental Property"
                    : "Post Property for Sale",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}



  Widget _propertyList(List<HouseFormData> list) {
    return SizedBox(
      height: 180,
      child: HorizontalList(
        children: list.map(_propertyCard).toList(),
      ),
    );
  }


Card _propertyCard(HouseFormData property) {
  final currentUser = FirebaseAuth.instance.currentUser;
  final currentUserId = currentUser?.uid;

  // Owner check
  final isOwner = currentUserId != null && currentUserId == property.ownerId;

  // Favorite check (you should load this set once per page)
  final isFavorited = favoriteHouseIds.contains(property.id!);

  return Card(
    elevation: 4.0,
    margin: const EdgeInsets.all(8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HouseDetail(
              property: property,
              photos: property.photoResponses,
              videos: property.videoResponses,
            ),
          ),
        );
      },
      child: SizedBox(
        height: 200,
        width: 170,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ---------------- IMAGE + FAVORITE ----------------
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: PNetworkImage(
                      property.imageUrl.trim(),
                      height: 80,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // ❤️ Favorite button
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      icon: Icon(
                        isFavorited
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavorited ? Colors.red : Colors.white,
                        size: 22,
                      ),
                      onPressed: () async {
                        if (currentUser == null) {
                          Fluttertoast.showToast(
                              msg: "Please login to save favorites");
                          return;
                        }

                        final favRef = FirebaseFirestore.instance
                            .collection('users')
                            .doc(currentUser.uid)
                            .collection('favorites')
                            .doc(property.id ?? '');

                        if (isFavorited) {
                          await favRef.delete();
                          favoriteHouseIds.remove(property.id);
                          Fluttertoast.showToast(
                              msg: "Removed from favorites");
                        } else {
                          await favRef.set({
                            'houseId': property.id,
                            'createdAt':
                                FieldValue.serverTimestamp(),
                          });
                          favoriteHouseIds.add(property.id!);
                          Fluttertoast.showToast(
                              msg: "Added to favorites");
                        }

                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // ---------------- PROPERTY NAME ----------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  property.propertyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ),

              // ---------------- LOCATION ----------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  "${property.address.city}, ${property.address.locality}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ),

              // ---------------- PRICE ----------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      property.transactionType.toLowerCase() == "rent"
                          ? "M/Rent"
                          : "Sell Price",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      NumberFormat.currency(symbol: "ETB ").format(
                        property.transactionType.toLowerCase() == "rent"
                            ? property.propertyPrice
                            : property.price,
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ---------------- OWNER ONLY TOGGLE ----------------
              if (isOwner)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Visible",
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Switch(
                        value: property.available,
                        onChanged: (bool val) async {
                          try {
                            await FirebaseFirestore.instance
                                .collection('houses')
                                .doc(property.id!)
                                .update({
                              'available': val,
                              'updatedAt':
                                  FieldValue.serverTimestamp(),
                            });

                            Fluttertoast.showToast(
                                msg: "Visibility updated");

                            setState(() {
                              property.available = val;
                            });
                          } catch (e) {
                            Fluttertoast.showToast(msg: "Error: $e");
                          }
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}














  Padding _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }












// ADDED
Widget _propertyTypeChips() {
  return SizedBox(
    height: 50,
    child: HorizontalList(
      children: List.generate(propertyTypes.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: ChoiceChip(
            label: Text(propertyTypes[index]),
            selected: _selectedPropertyTypeIndex == index,
            selectedColor: appUtils.colorCurve,
            onSelected: (selected) {
              setState(() {
                _selectedPropertyTypeIndex = selected ? index : -1;
                if (!selected) propertyTypeList = [];
              });

              selected
                  ? _filterPropertiesByType(propertyTypes[index])
                  : null;
            },
          ),
        );
      }),
    ),
  );
}


Padding _buildChoiceChip(int index, String name) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: ChoiceChip(
      label: Text(name),
      selected: _selectedIndex == index,
      selectedColor: appUtils.colorCurve,
      onSelected: (v) {
        setState(() => _selectedIndex = v ? index : -1);
        _selectedCity = v ? name : null; // update selected city

        _filterProperties(
          type: _selectedPropertyType, // current selected property type
          city: _selectedCity,
        );
      },
    ),
  );
}





}
