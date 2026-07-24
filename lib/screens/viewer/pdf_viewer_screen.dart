import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../services/file_service.dart';

class PdfViewerScreen extends StatelessWidget {
  final File file;
  const PdfViewerScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(file.uri.pathSegments.last, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: () => FileService.shareFile(file.path)),
          IconButton(icon: const Icon(Icons.open_in_new), onPressed: () => FileService.openFile(file.path)),
        ],
      ),
      body: SfPdfViewer.file(file),
    );
  }
}