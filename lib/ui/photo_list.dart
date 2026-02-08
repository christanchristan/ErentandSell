import 'package:flutter/material.dart';
import 'package:home_rent/utils/responsive_screen.dart';
import 'package:home_rent/services/upload_image.dart';
import 'package:home_rent/services/network_image.dart';
class PhotosList extends StatefulWidget {
  /// List of image URLs or local file paths
  final List<String> photoList;

  const PhotosList({
    super.key,
    required this.photoList,
  });

  @override
  State<PhotosList> createState() => _PhotosListState();
}

class _PhotosListState extends State<PhotosList> {
  late Screen size;

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    if (widget.photoList.isEmpty) {
      return const Center(
        child: Text("No images found"),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.getWidthPx(8)),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        itemCount: widget.photoList.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _showImage(context, index),
            child: Hero(
              tag: 'image_$index',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size.getWidthPx(8)),
                  border: Border.all(color: Colors.grey.shade400),
                  image: DecorationImage(
                    image: NetworkImage(widget.photoList[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImage(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: const Text('House Photos'),
            elevation: 0,
          ),
         body: Center(
  child: Hero(
    tag: 'image_$index',
    child: PNetworkImage(
      widget.photoList[index].trim(),
      fit: BoxFit.contain,
    ),
  ),
),

       
       
        ),
      ),
    );
  }
}
