import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:home_rent/model/house.dart';
import 'package:home_rent/ui/house_detail.dart';
import 'package:home_rent/utils/responsive_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';

// Colors
const Color colorCurve = Color(0xFF42A5F5);
const Color backgroundColor = Colors.white;

class SearchResultPage extends StatefulWidget {
  final String? userRef;
  final Map<String, dynamic>? filters; // optional filters
  final List<HouseFormData>? searchResults; // optional pre-fetched results

  const SearchResultPage({super.key, this.userRef, this.filters, this.searchResults});

  @override
  _SearchResultPageState createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage> {

Future<void> addToFavorites(String userId, String houseId) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('favorites')
      .doc(houseId)
      .set({
    'houseId': houseId,
    'createdAt': FieldValue.serverTimestamp(),
  });
}

Future<void> removeFromFavorites(String userId, String houseId) async {
  await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('favorites')
      .doc(houseId)
      .delete();
}


  late Screen size;
  late List<bool> _isPressed;
  late Future<List<HouseFormData>> _futureHouses;

  @override
  void initState() {
    super.initState();
    debugPrint('Logged-in userRef: ${widget.userRef}');
    _isPressed = [];

    if (widget.searchResults != null) {
      // If pre-fetched results are provided, use them
      _futureHouses = Future.value(widget.searchResults!);
    } else {
      // Otherwise, fetch from Firebase based on filters
      _futureHouses = _fetchHousesFromFirebase();
    }
  }

  /// Build Firestore query based on filters
  Query _buildQuery() {
    Query query = FirebaseFirestore.instance.collection('houses');

    final filters = widget.filters;

    if (filters == null) return query;

    // City filter
    if (filters['city'] != null && filters['city'] != '') {
      query = query.where('address.city', isEqualTo: filters['city']);
    }

    // Locality filter
if (filters['locality'] != null && filters['locality'] != '') {
  query = query.where('address.locality', isEqualTo: filters['locality']);
}

    // Property types
    if (filters['propertyTypes'] != null && (filters['propertyTypes'] as List).isNotEmpty) {
      query = query.where('propertyType', whereIn: filters['propertyTypes']);
    }

    // Rooms
    if (filters['rooms'] != null && (filters['rooms'] as List).isNotEmpty) {
      query = query.where('room', whereIn: filters['rooms']);
    }

    // Rent range
    if (filters['minPrice'] != null && filters['maxPrice'] != null) {
      query = query
          .where('propertyPrice', isGreaterThanOrEqualTo: filters['minPrice'])
          .where('propertyPrice', isLessThanOrEqualTo: filters['maxPrice']);
    }

    // Only available houses
    query = query.where('available', isEqualTo: true);

    // Order by newest first
    query = query.orderBy('createdAt', descending: true);

    return query;
  }

  /// Fetch houses from Firebase
  Future<List<HouseFormData>> _fetchHousesFromFirebase() async {
    try {
      QuerySnapshot snapshot = await _buildQuery().get();

      List<HouseFormData> houses = snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return HouseFormData.fromMap(data, docId: doc.id);
      }).toList();

      return houses;
    } catch (e) {
      debugPrint("Error fetching houses: $e");
      return [];
    }
  }




  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: FutureBuilder<List<HouseFormData>>(
        future: _futureHouses,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No properties found for your search."),
            );
          }

          final houseList = snapshot.data!;

          // Initialize _isPressed based on houseList
          if (_isPressed.length != houseList.length) {
            _isPressed = List.filled(houseList.length, false);
          }

          return ListView.builder(
            itemCount: houseList.length,
            itemBuilder: (context, index) {
              final house = houseList[index];
              return Column(
                children: [
                  if (index == 0) upperPart(),
                  SizedBox(height: index == 0 ? 10 : 0),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: getCard(house, index),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ================= UI PARTS =================
  Widget upperPart() {
    return Stack(
      children: [
        ClipPath(
          clipper: WaveClipperOne(),
          child: Container(
            height: size.getWidthPx(140),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [colorCurve, colorCurve],
              ),
            ),
          ),
        ),
        Column(
          children: [
            Container(
              padding: EdgeInsets.only(top: size.getWidthPx(6)),
              child: Column(
                children: [
                  titleWidget(),
                  SizedBox(height: size.getWidthPx(1)),
                  upperBoxCard(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget getCard(HouseFormData house, int index) {
    return Stack(
      children: [
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(8),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HouseDetail(property: house),
                ),
              );
            },
            child: Column(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(10)),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.92,
                    height: MediaQuery.of(context).size.height * 0.25,
                    child: Image.network(
                      house.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.error)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        house.propertyName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(house.propertyDesc),
                      const SizedBox(height: 4),
                      Text('Location: ${house.address.locality}'),
                      const SizedBox(height: 4),
                      Text('Rent: Br ${house.propertyPrice} / month'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 20,
          top: 20,
          child: ClipOval(
            child: Container(
              width: 40,
              height: 40,
              color: Colors.white,
              child: IconButton(
                icon: Icon(
                  Icons.favorite,
                  color: _isPressed[index] ? Colors.blue[700] : Colors.grey,
                ),
               


              onPressed: () async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    Fluttertoast.showToast(msg: "Please login to use favorites");
    return;
  }

  final String houseId = house.id?? ''; // ✅ FIX

  if (houseId.isEmpty) {
    Fluttertoast.showToast(msg: "Invalid house");
    return;
  }

  setState(() {
    _isPressed[index] = !_isPressed[index];
  });

  try {
    if (_isPressed[index]) {
      await addToFavorites(user.uid, houseId);
      Fluttertoast.showToast(msg: "Added to favorites");
    } else {
      await removeFromFavorites(user.uid, houseId);
      Fluttertoast.showToast(msg: "Removed from favorites");
    }
  } catch (e) {
    Fluttertoast.showToast(msg: "Failed to update favorites");
  }
},



             
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget titleWidget() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Which type of Properties",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                "would you like to rent?",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Card upperBoxCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: EdgeInsets.symmetric(horizontal: size.getWidthPx(20)),
      child: SizedBox(
        height: size.getWidthPx(60),
        child: Center(child: _searchWidget()),
      ),
    );
  }

  Widget _searchWidget() {
    return Container(
      height: size.getWidthPx(40),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: colorCurve),
          SizedBox(width: 10),
          Text("Customize your search..."),
        ],
      ),
    );
  }
}
