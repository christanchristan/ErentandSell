import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'page_add_house.dart'; // <- the file where your uploadFiles() function is
class UploadPage extends StatefulWidget {
  final List<XFile> files;
  UploadPage({required this.files});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  Map<String, double> progressMap = {}; // track progress per file
  List<String> uploadedUrls = [];

  @override
  void initState() {
    super.initState();
    startUpload();
  }

  void startUpload() async {
    uploadedUrls = await uploadFiles(widget.files, (fileName, progress) {
      setState(() {
        progressMap[fileName] = progress;
      });
    });

    Fluttertoast.showToast(msg: 'All uploads completed!');
    print('All URLs: $uploadedUrls');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Uploading Files')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: widget.files.map((file) {
          double progress = progressMap[file.name] ?? 0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(file.name),
              SizedBox(height: 4),
              LinearProgressIndicator(value: progress / 100),
              SizedBox(height: 4),
              Text('${progress.toStringAsFixed(2)}%'),
              SizedBox(height: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}
