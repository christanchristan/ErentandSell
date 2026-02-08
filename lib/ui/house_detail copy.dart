import 'package:flutter/material.dart';
import '../model/models.dart';
import 'video_player_page.dart';

class HouseDetail extends StatefulWidget {
  final Property property;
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
  late Property property;
  bool _fireStatus = false; // Example: favorite/fire status

  @override
  void initState() {
    super.initState();
    property = widget.property;
    // Load favorite or other statuses here if needed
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
            // Main property image
            SizedBox(
              height: 250,
              width: double.infinity,
              child: property.imageUrl.isNotEmpty
                  ? Image.network(
                      property.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.error)),
                    )
                  : Container(color: Colors.grey),
            ),
            const SizedBox(height: 10),
            getCards(),
          ],
        ),
      ),
    );
  }

  /// ----------------- CARDS -----------------
  Widget getFirstCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _iconButtonCard(Icons.phone, Colors.green, 'Call'),
            _iconButtonCard(Icons.message, Colors.red, 'Chat'),
            _iconButtonCard(Icons.account_balance_wallet, Colors.blue, 'Pay Rent'),
          ],
        ),
      ),
    );
  }

  Widget _iconButtonCard(IconData icon, Color bg, String tooltip) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(25)),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        tooltip: tooltip,
        onPressed: () {},
      ),
    );
  }

  Widget getSecondCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${property.propertyName} in ${property.propertyCity}', style: const TextStyle(fontSize: 18)),
          
          ],
        ),
      ),
    );
  }

  Widget getThirdCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Rent per month', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 8),
                Text('Birr 0', style: TextStyle(fontSize: 18)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rent per month', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Text('${property.propertyPrice}', style: const TextStyle(fontSize: 18)),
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
      margin: const EdgeInsets.all(8),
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

  Widget getFifthCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('OVERVIEW', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(property.propertyDesc),
          ],
        ),
      ),
    );
  }

  Widget getSixthCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AMENITIES', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              children: [
                _amenityIcon('Fire Safety'),
                _amenityIcon('Air Conditioner'),
                _amenityIcon('Swimming Pool'),
                _amenityIcon('Wi-Fi'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _amenityIcon(String name) {
    IconData icon = Icons.home;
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
        radius: 25,
        backgroundColor: color,
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget getSeventhCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ADDRESS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(property.propertyLocation),
            Text(property.propertyCity),
          ],
        ),
      ),
    );
  }

  Widget getEighthCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CUSTOMER PHOTOS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 100,
              color: Colors.grey[300],
              child: const Center(child: Text('Photos Placeholder')),
            ),
          ],
        ),
      ),
    );
  }

  Widget getMediaCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PHOTOS BY OWNER', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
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
                            child: Image.network(photo.urls.small, width: 150, fit: BoxFit.cover),
                          ),
                        );
                      },
                    )
                  : const Center(child: Text('No photos available')),
            ),
            const SizedBox(height: 16),
            const Text('VIDEOS BY OWNER', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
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
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => VideoPlayerPage(video.videoUrl)),
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(video.thumbnailUrl, width: 150, fit: BoxFit.cover),
                                ),
                                const Positioned.fill(
                                  child: Center(
                                    child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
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

  Widget getTenthCard() {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('OWNER DETAILS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 80,
              color: Colors.grey[200],
              child: const Center(child: Text('Owner Detail Placeholder')),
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
        getEighthCard(),
        getMediaCard(),
        getTenthCard(),
      ],
    );
  }
}
