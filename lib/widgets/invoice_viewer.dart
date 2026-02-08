import 'dart:io';
import 'package:flutter/material.dart';

class PdfViewer extends StatelessWidget {
  final File file;
  final String? invoiceNo; // optional

  const PdfViewer({
    super.key,
    required this.file,
    this.invoiceNo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(invoiceNo != null ? 'Invoice #$invoiceNo' : 'Invoice'),
      ),
      body: Center(
        child: Text('PDF Viewer for file: ${file.path}'),
      ),
    );
  }
}
