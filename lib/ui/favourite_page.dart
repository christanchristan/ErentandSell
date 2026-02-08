import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../model/house.dart';
import 'house_detail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:home_rent/services/network_image.dart';

class FavouritePage extends StatefulWidget {
  final String userId;

  const FavouritePage({super.key, required this.userId});

  @override
  State<FavouritePage> createState() => _FavouritePageState();
}

class _FavouritePageState extends State<FavouritePage> {
  /// Remove from favorites
  Future<void> _removeFromFavourite(HouseFormData house) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('favorites')
          .doc(house.id)
          .delete();

      Fluttertoast.showToast(msg: "Removed from favourites");
    } catch (e) {
      Fluttertoast.showToast(msg: "Error removing favourite: $e");
    }
  }

  Card _propertyCard(HouseFormData house) {
    return Card(
      elevation: 4,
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
                property: house,
                photos: house.photoResponses,
                videos: house.videoResponses,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: PNetworkImage(
                house.imageUrl.trim(),
                height: 140,
                fit: BoxFit.cover,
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
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${house.address.city}, ${house.address.locality}",
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    NumberFormat.currency(symbol: "ETB ")
                        .format(house.propertyPrice),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Stream of favorite houses
  Stream<List<HouseFormData>> _favouriteHousesStream() {
    final favCollection = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('favorites')
        .orderBy('createdAt', descending: true);

    return favCollection.snapshots().asyncMap((favSnapshot) async {
      if (favSnapshot.docs.isEmpty) return [];

      final houseIds = favSnapshot.docs.map((doc) => doc.id).toList();

      if (houseIds.isEmpty) return [];

      final houseSnapshot = await FirebaseFirestore.instance
          .collection('houses')
          .where(FieldPath.documentId, whereIn: houseIds)
          .get();

      final houses = houseSnapshot.docs.map((doc) {
        return HouseFormData.fromMap(
          doc.data(),
          docId: doc.id,
        );
      }).toList();

      return houses;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Favourites"),
        backgroundColor: const Color(0xFF42A5F5),
      ),
      body: StreamBuilder<List<HouseFormData>>(
        stream: _favouriteHousesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error loading favourites: ${snapshot.error}"),
            );
          }

          final favouriteHouses = snapshot.data ?? [];

          if (favouriteHouses.isEmpty) {
            return const Center(
              child: Text(
                "No favourites yet ❤️",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            itemCount: favouriteHouses.length,
            itemBuilder: (context, index) {
              final house = favouriteHouses[index];
       
       return ListTile(
  leading: const Icon(FontAwesomeIcons.house),
  title: Text(house.propertyName),
  subtitle: Text(
    "${house.address.city}  • ETB ${house.propertyPrice}",
  ),
  trailing: IconButton(
    icon: const Icon(Icons.delete, color: Colors.red),
    onPressed: () => _removeFromFavourite(house),
  ),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HouseDetail(
          property: house,
          photos: house.photoResponses,
          videos: house.videoResponses,
        ),
      ),
    );
  },
);

           
           
            },
          );
        },
      ),
    );
  }
}
