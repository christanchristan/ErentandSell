import 'package:flutter/material.dart';
import 'package:home_rent/model/house.dart';
import 'package:home_rent/model/local_user.dart';
import '../model/media.dart';
import 'package:intl/intl.dart';

import 'video_player_page.dart';
import 'package:home_rent/ui/page_payment.dart';
import '../services/network_image.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:home_rent/ui/page_login.dart';

class HouseDetail extends StatefulWidget {
  final HouseFormData property;
  final List<PhotoResponse> photos;
  final List<VideoResponse> videos;

  const HouseDetail({
    super.key,
    required this.property,
    this.photos = const [],
    this.videos = const [],
  });

  @override
  _HouseDetailState createState() => _HouseDetailState();
}

class _HouseDetailState extends State<HouseDetail> {
  late HouseFormData property;
  bool _fireStatus = false;

  @override
  void initState() {
    super.initState();
    property = widget.property;
  }

  // Fetch owner info from Firestore
  Future<LocalUser?> fetchOwner(String ownerId) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(ownerId).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return LocalUser(
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      city: data['city'] ?? '',
      mobileNo: data['mobileNo'] ?? '',
      email: data['email'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(property.propertyName),
        backgroundColor: Colors.blue[700],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 250,
              width: double.infinity,
              child: property.imageUrl.isNotEmpty
                  ? PNetworkImage(
                      property.imageUrl.trim(),
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                          size: 40,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            getCards(),
          ],
        ),
      ),
    );
  }

  Widget _iconButtonCard(IconData icon, Color bg, String tooltip) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }


Widget getFirstCard() {
  final user = FirebaseAuth.instance.currentUser; // current user
  final bool isLoggedIn = user != null;

  // Define final variables for current user info
  final String? currentUserId = user?.uid;
  final String? currentUserEmail = user?.email;
  final String? currentUserName = user?.displayName;
  final String? currentPhone = user?.phoneNumber;

  return Card(
    elevation: 6,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(140, 40),
              backgroundColor: Colors.blue,
            ),
            onPressed: () async {
              if (!isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
                return;
              }

              // USER IS LOGGED IN → CONTINUE PAYMENT
              final owner = await fetchOwner(property.ownerId);
              if (owner == null) {
                Fluttertoast.showToast(msg: "Owner not found");
                return;
              }

              // Use the final variables here instead of accessing `user` again
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => 
                  
                  PaymentPage(
                    house: property,
                    ownerFirstName: owner.firstName,
                    ownerLastName: owner.lastName,
                    ownerEmail: owner.email,
                    ownerMobileNo: owner.mobileNo,
                    currentUserId: user!.uid,
                    currentUserEmail: currentUserEmail,
                    currentUserName: currentUserName,
                     currentPhone: user.phoneNumber,
                     
                  ),
               
               
                ),
              );
            },
            child: Text(
              isLoggedIn
                  ? "Pay to get full Address"
                  : "Login to get Address",
              style: const TextStyle(
                fontSize: 16,
                color: Color.fromARGB(255, 196, 121, 121),
              ),
            ),
          ),

          _iconButtonCard(Icons.phone, Colors.green, 'Call'),
          _iconButtonCard(Icons.message, Colors.red, 'Chat'),
         
        ],
      ),
    ),
  );
}





 Widget getSecondCard() {
  return Card(
    elevation: 6,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${property.propertyName} in ${property.propertyCity}',
              style: const TextStyle(fontSize: 18),
              overflow: TextOverflow.ellipsis, // adds "..." if text is too long
            ),
          ),
        ],
      ),
    ),
  );
}



Widget getThirdCard() {
  // Decide the label dynamically
  final priceLabel = property.transactionType.toLowerCase() == "rent"
      ? "M/Rent"  // short and professional for monthly rent
      : "Sell Price";

  return Card(
    elevation: 6,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            priceLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          Text(
            NumberFormat.currency(symbol: "ETB ").format(property.propertyPrice),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.green,
            ),
          ),
        ],
      ),
    ),
  );
}


  Widget getFourthCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Available'),
            Text(property.available ? 'Yes' : 'No'),
          ],
        ),
      ),
    );
  }

Widget _mapDetail({
  required IconData icon,
  required String label,
  dynamic value,
  String? suffix,
}) {
  // hide if null, empty string, or zero
  if (value == null) return const SizedBox.shrink();
  if (value is String && value.trim().isEmpty) return const SizedBox.shrink();
  if (value is num && value == 0) return const SizedBox.shrink();

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text('$value${suffix ?? ''}'),
        ),
      ],
    ),
  );
}
Widget _mapDescription(dynamic description) {
  if (description == null || description.toString().trim().isEmpty) {
    return const SizedBox.shrink();
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 12),
      const Divider(),
      const Text(
        'Description',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      Text(description.toString()),
    ],
  );
}

 Widget getFifthCard(Map<String, dynamic> overview) {
  // Convert the overview map into a list of displayable items
  final entries = <Map<String, dynamic>>[
    {'icon': Icons.home, 'label': 'Property Name', 'value': overview['propertyName']},
    {'icon': Icons.business, 'label': 'Property Type', 'value': overview['propertyType']},
    {'icon': Icons.bed, 'label': 'Rooms', 'value': overview['room']},
    {'icon': Icons.bathtub, 'label': 'Bathrooms', 'value': overview['bathroom']},
    {'icon': Icons.square_foot, 'label': 'Built-up Area', 'value': overview['builtUpArea'], 'suffix': ' sqm'},
    {'icon': Icons.attach_money, 'label': 'Deposit Amount', 'value': overview['depositAmount']},
    {'icon': Icons.chair, 'label': 'Furnishing Status', 'value': overview['farnistatus']},
    {'icon': Icons.person, 'label': 'Preferred Type', 'value': overview['preferredType']},
    // --- Vehicle ---
    {'icon': Icons.directions_car, 'label': 'Brand', 'value': overview['Brand']},
    {'icon': Icons.calendar_today, 'label': 'Model Year', 'value': overview['Model Year']},
    {'icon': Icons.local_gas_station, 'label': 'Fuel Type', 'value': overview['Fuel Type']},
    {'icon': Icons.settings, 'label': 'Transmission', 'value': overview['Transmission']},
    {'icon': Icons.speed, 'label': 'Mileage', 'value': overview['Mileage']},
    {'icon': Icons.color_lens, 'label': 'Color', 'value': overview['Color']},
    {'icon': Icons.check_circle, 'label': 'Condition', 'value': overview['Condition']},
    {'icon': Icons.attach_money, 'label': 'Price', 'value': overview['Price']},
    // --- Equipment ---
    {'icon': Icons.power, 'label': 'Power / Capacity', 'value': overview['Power / Capacity']},
    {'icon': Icons.local_shipping, 'label': 'Delivery Available', 'value': overview['Delivery Available']},
    {'icon': Icons.branding_watermark, 'label': 'Equipment Brand', 'value': overview['Equipment Brand']},
    {'icon': Icons.model_training, 'label': 'Equipment Model', 'value': overview['Equipment Model']},
    {'icon': Icons.check_circle_outline, 'label': 'Equipment Condition', 'value': overview['Equipment Condition']},
    // --- Event ---
    {'icon': Icons.people, 'label': 'Capacity', 'value': overview['Capacity']},
    {'icon': Icons.timer, 'label': 'Rental Duration', 'value': overview['Rental Duration']},
    {'icon': Icons.local_shipping, 'label': 'Delivery Available Event', 'value': overview['Delivery Available Event']},
  ];

  return Card(
    elevation: 6,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Property Overview',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Loop through entries and only display those that are not null/empty
          ...entries.where((e) => e['value'] != null && e['value'].toString().isNotEmpty).map((e) {
            return _mapDetail(
              icon: e['icon'],
              label: e['label'],
              value: e['value'],
              suffix: e['suffix'],
            );
          }).toList(),

          // Optional description / owner remarks
          if (overview['description'] != null && overview['description'].toString().isNotEmpty)
            _mapDescription(overview['description']),
        ],
      ),
    ),
  );
}


  Widget getMediaCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PHOTOS BY OWNER',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: widget.photos.isNotEmpty
                  ? ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.photos.length,
                      itemBuilder: (_, index) {
                        final photo = widget.photos[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: PNetworkImage(
                              photo.url.trim(),
                              width: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    )
                  : const Center(child: Text('No Video available')),
            ),
            const SizedBox(height: 20),
            const Text(
              'VIDEOS BY OWNER',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: widget.videos.isNotEmpty
                  ? ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.videos.length,
                      itemBuilder: (_, index) {
                        final video = widget.videos[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoPlayerPage(video.url),
                                ),
                              );
                            },
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: PNetworkImage(
                                    video.url.trim(),
                                    width: 150,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const Positioned.fill(
                                  child: Center(
                                    child: Icon(
                                      Icons.play_circle_fill,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : const Center(child: Text('No videos available')),
            ),
          ],
        ),
      ),
    );
  }

  Widget getCards() {
    return Column(
      children: [
        getFirstCard(),
        getSecondCard(),
        getThirdCard(),
        getFourthCard(),
        getFifthCard(property.overviewMap),
    
        getMediaCard(),
        const SizedBox(height: 20),
      ],
    );
  }
}
