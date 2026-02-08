import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_rent/model/house.dart';
import 'package:image_picker/image_picker.dart';
import 'package:home_rent/ui/house_detail.dart';
import 'package:home_rent/model/property.dart';
import 'package:home_rent/LocalBindings.dart';

bool _status = true;
bool _uploadStatus = false;
bool _isImageSelected = false;

class Choice {
  const Choice({required this.title, required this.icon});
  final String title;
  final IconData icon;
}

const List<Choice> choices = <Choice>[
  Choice(title: 'Save Images', icon: Icons.save),
  Choice(title: 'View House', icon: Icons.check),
];

class MultiImage extends StatefulWidget {
  final HouseFormData property;

  const MultiImage({super.key, required this.property});

  @override
  State<MultiImage> createState() => _MultiImageState();
}

class _MultiImageState extends State<MultiImage> {
  final ImagePicker _picker = ImagePicker();
  List<XFile> images = [];
  final List<String> localImages = [];

  @override
  void initState() {
    super.initState();
    _status = true;
    _uploadStatus = false;
    _isImageSelected = false;
  }

  Widget buildGridView() {
    return GridView.count(
      crossAxisCount: 3,
      children: images
          .map(
            (file) => Padding(
              padding: const EdgeInsets.all(4.0),
              child: Image.file(
                File(file.path),
                fit: BoxFit.cover,
              ),
            ),
          )
          .toList(),
    );
  }

  /// Convert image to Base64 and store locally
  Future<void> _saveImagesLocally() async {
    setState(() => _uploadStatus = true);

    localImages.clear();
    for (final file in images) {
      final bytes = await File(file.path).readAsBytes();
      final String base64Image = base64Encode(bytes);
      localImages.add(base64Image);
    }

    await LocalStorage.sharedInstance.setUserRef(
      key: 'house_images_${widget.property.id}',
      value: jsonEncode(localImages),
    );

    setState(() {
      _status = false;
      _uploadStatus = false;
    });
  }

  Future<void> loadAssets() async {
    try {
      final List<XFile>? pickedImages = await _picker.pickMultiImage();
      if (pickedImages != null && pickedImages.isNotEmpty) {
        setState(() {
          images = pickedImages;
          _isImageSelected = true;
        });
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add House Images"),
        backgroundColor: Colors.blue[700],
        actions: _isImageSelected
            ? [
                _status
                    ? IconButton(
                        icon: Icon(choices[0].icon),
                        onPressed: _saveImagesLocally,
                      )
                    : IconButton(
                        icon: Icon(choices[1].icon),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  HouseDetail(property: widget.property),
                            ),
                          );
                        },
                      ),
              ]
            : null,
      ),
      body: _uploadStatus
          ? const Center(child: CircularProgressIndicator())
          : images.isEmpty
              ? const Center(child: Text('No images selected'))
              : buildGridView(),
      floatingActionButton: FloatingActionButton(
        onPressed: loadAssets,
        backgroundColor: Colors.blue[700],
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
