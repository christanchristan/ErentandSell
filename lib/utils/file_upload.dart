import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

/// Make sure Firebase.initializeApp() is called in main.dart before using this.
class FileUploader {
  /// Uploads a list of files to Firebase Storage.
  /// [folder] = destination folder, default = 'uploads'
  /// Returns a list of download URLs for successfully uploaded files.
  static Future<List<String>> uploadFiles(
    List<XFile> files, {
    String folder = 'uploads', // NEW: folder parameter
  }) async {
    List<String> uploadedUrls = [];
    final storage = FirebaseStorage.instance;

    for (var file in files) {
      try {
        String fileName = path.basename(file.path);
        Reference ref = storage.ref().child('$folder/$fileName'); // use folder

        UploadTask uploadTask;

        if (kIsWeb) {
          // For web: use bytes
          final bytes = await file.readAsBytes();
          uploadTask = ref.putData(bytes);
        } else {
          // For mobile: use File
          uploadTask = ref.putFile(File(file.path));
        }

        // Optional: listen to progress
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          double progress =
              (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          print('Uploading ${file.name}: ${progress.toStringAsFixed(2)}%');
        });

        // Wait until upload completes
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        uploadedUrls.add(downloadUrl);
        print('Upload complete: ${file.name} → $downloadUrl');
      } catch (e) {
        print('Upload error for ${file.name}: $e');
        Fluttertoast.showToast(msg: 'Upload error for ${file.name}: $e');
      }
    }

    return uploadedUrls;
  }
}
