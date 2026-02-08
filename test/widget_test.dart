import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:home_rent/ui/house_detail.dart';
import 'package:home_rent/model/property.dart';

bool _status = true;

class Choice {
  const Choice({required this.title, required this.icon});
  final String title;
  final IconData icon;
}

const List<Choice> choices = <Choice>[
  Choice(title: 'Upload', icon: Icons.cloud_upload),
  Choice(title: 'Post House Deal', icon: Icons.check),
];

class ChoiceCard extends StatelessWidget {
  final Choice choice;

  const ChoiceCard({super.key, required this.choice});

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle = Theme.of(context).textTheme.headlineMedium!;
    return Card(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Icon(choice.icon, size: 128.0, color: textStyle.color),
            Text(choice.title, style: textStyle),
          ],
        ),
      ),
    );
  }
}

class MultiImage extends StatefulWidget {
  final Property property;

  const MultiImage({super.key, required this.property});

  @override
  State<MultiImage> createState() => _MultiImageState();
}

class _MultiImageState extends State<MultiImage> {
  final ImagePicker _picker = ImagePicker();
  List<XFile> images = [];
  List<String> imageDataPath = [];
  bool _uploadStatus = false;

  bool get _isImageSelected => images.isNotEmpty;

  Widget buildGridView() {
    return GridView.count(
      crossAxisCount: 3,
      children: List.generate(images.length, (index) {
        final file = images[index];
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: Image.file(
            File(file.path),
            fit: BoxFit.cover,
          ),
        );
      }),
    );
  }

  Future<void> loadAssets() async {
    try {
      final List<XFile>? resultList = await _picker.pickMultiImage();
      if (resultList != null) {
        setState(() {
          images = resultList;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error selecting images: $e")),
      );
    }
  }

  Future<void> _uploadImages() async {
    setState(() {
      _uploadStatus = true;
    });

    imageDataPath.clear();

    for (final file in images) {
      // Simulate upload: just store a pseudo path
      imageDataPath.add(file.path); 
      // In real app, upload to server and store returned URL
    }

    setState(() {
      _uploadStatus = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Add House Images"),
        backgroundColor: Colors.blue[700],
        actions: _isImageSelected
            ? [
                _status
                    ? IconButton(
                        icon: Icon(choices[0].icon),
                        onPressed: _uploadImages,
                      )
                    : IconButton(
                        icon: Icon(choices[1].icon),
                        onPressed: () {
                          // Update property images locally
                          widget.property.imageUrl = imageDataPath.join(', ');
                          // Navigate to HouseDetail page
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
          : Column(
              children: [
                Expanded(child: buildGridView()),
              ],
            ),
      floatingActionButton: _status
          ? FloatingActionButton(
              onPressed: loadAssets,
              backgroundColor: Colors.blue[700],
              child: const Icon(Icons.add_a_photo),
            )
          : null,
    );
  }
}
