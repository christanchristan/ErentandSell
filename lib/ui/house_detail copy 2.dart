import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/responsive_screen.dart';
import '../model/models.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'video_player_page.dart';

class HouseDetail extends StatefulWidget {
  final Property property; // Accept Property object
  final List<PhotoResponse> photos;
  final List<VideoResponse> videos;

  const HouseDetail({
    required this.property,
    this.photos = const [],
    this.videos = const [],
    super.key,
  });

  @override
  _HouseDetailState createState() => _HouseDetailState();
}

class _HouseDetailState extends State<HouseDetail> {
  late Property property;
  bool _fireStatus = false;

  @override
  void initState() {
    super.initState();
    property = widget.property;
    // Here you could load user data or favorite status from Firestore
    // For now we keep _fireStatus = false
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
            // Image / Carousel placeholder
            SizedBox(
              height: 250,
              width: double.infinity,
              child: property.imageUrl.isNotEmpty
                  ? Image.network(
                      property.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Center(child: Icon(Icons.error)),
                    )
                  : Container(color: Colors.grey),
            ),
            SizedBox(height: 10),
            getCards(),
          ],
        ),
      ),
    );
  }

  /// ------------------------ CARDS ------------------------
  Widget getFirstCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            _iconButtonCard(Icons.phone, Colors.greenAccent.shade700, 'Call'),
            SizedBox(width: 16),
            _iconButtonCard(Icons.message, Colors.redAccent, 'Chat'),
            SizedBox(width: 16),
            _iconButtonCard(Icons.account_balance_wallet, Colors.blueAccent, 'Pay Rent'),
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
        borderRadius: BorderRadius.circular(25),
        color: bg,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        tooltip: tooltip,
        onPressed: () {
          // Implement actual action like call, chat, or pay rent
        },
      ),
    );
  }

  Widget getSecondCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${property.propertyName} in ${property.propertyCity}',
                style: TextStyle(fontSize: 18)),
            Text('${property.propertyPrice} Birr/month',
                style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  Widget getThirdCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Security Deposit', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 8),
                Text('Birr 0', style: TextStyle(fontSize: 18)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rent per month', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 8),
                Text('${property.propertyPrice}', style: TextStyle(fontSize: 18)),
              ],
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
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Available', style: TextStyle(fontSize: 16)),
            Text(property.available ? 'Yes' : 'No', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget getFifthCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('OVERVIEW',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _overviewItem(Icons.bed, property.propertyDesc),
                _overviewItem(Icons.bathtub, property.propertyDesc),
                _overviewItem(Icons.home, property.propertyDesc),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _overviewItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blue[700]),
        SizedBox(height: 4),
        Text(text, style: TextStyle(fontSize: 14)),
      ],
    );
  }

  /// ------------------------ MEDIA CARD ------------------------
  Widget getMediaCard() {
    return Center(
      child: Card(
        elevation: 6,
        child: InkWell(
          splashColor: Colors.blue.withAlpha(30),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0.0),
            child: Container(
              padding: EdgeInsets.fromLTRB(15, 16, 15, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photos Section
                  Text(
                    'PHOTOS BY OWNER',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black.withOpacity(0.7),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 150,
                    child: widget.photos.isNotEmpty
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.photos.length,
                            itemBuilder: (context, index) {
                              final photo = widget.photos[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    photo.urls.small,
                                    width: 150,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          )
                        : Center(child: Text("No photos available")),
                  ),
                  SizedBox(height: 20),

                  // Videos Section
                  Text(
                    'VIDEOS BY OWNERS',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black.withOpacity(0.7),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 150,
                    child: widget.videos.isNotEmpty
                        ? ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.videos.length,
                            itemBuilder: (context, index) {
                              final video = widget.videos[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            VideoPlayerPage(video.videoUrl),
                                      ),
                                    );
                                  },
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          video.thumbnailUrl,
                                          width: 150,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: 50,
                                        left: 50,
                                        child: Icon(
                                          Icons.play_circle_fill,
                                          color: Colors.white.withOpacity(0.8),
                                          size: 40,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : Center(child: Text("No videos available")),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget getSixthCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('DESCRIPTION',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 8),
            Text(property.propertyDesc),
          ],
        ),
      ),
    );
  }

  Widget getSeventhCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('AMENITIES',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 8),
            Wrap(
              children: [
                _amenityIcon('Fire Safety'),
                _amenityIcon('Air Conditioner'),
                _amenityIcon('Swimming Pool'),
                _amenityIcon('Wi-Fi'),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _amenityIcon(String name) {
    IconData icon = Icons.home; // default
    Color color = Colors.blue;
    switch (name) {
      case 'Fire Safety':
        icon = Icons.local_fire_department;
        color = Colors.orange;
        break;
      case 'Air Conditioner':
        icon = Icons.ac_unit;
        color = Colors.cyan;
        break;
      case 'Swimming Pool':
        icon = Icons.pool;
        color = Colors.blueAccent;
        break;
      case 'Wi-Fi':
        icon = Icons.wifi;
        color = Colors.green;
        break;
    }
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CircleAvatar(
        backgroundColor: color,
        radius: 25,
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget getEightCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ADDRESS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(property.propertyLocation),
            Text(property.propertyCity),
          ],
        ),
      ),
    );
  }

  Widget getNinthCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('PICTURES BY CUSTOMERS',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(
              height: 100,
              color: Colors.grey[300],
              child: Center(child: Text('Photos Placeholder')),
            ),
          ],
        ),
      ),
    );
  }

  Widget getTenthCard() {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('OWNER\'S DETAIL',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(
              height: 80,
              color: Colors.grey[200],
              child: Center(child: Text('Owner Detail Placeholder')),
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
        getFifthCard(),
        getSixthCard(),
        getSeventhCard(),
        getEightCard(),
        getNinthCard(),
        getMediaCard(), // Uses photos and videos passed via widget
        getTenthCard(),
      ],
    );
  }
}
