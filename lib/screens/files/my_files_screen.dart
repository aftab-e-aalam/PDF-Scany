import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/pdf_file_model.dart';
import '../../services/file_service.dart';
import '../viewer/pdf_viewer_screen.dart';

class MyFilesScreen extends StatefulWidget {
  const MyFilesScreen({super.key});

  @override
  State<MyFilesScreen> createState() => _MyFilesScreenState();
}

class _MyFilesScreenState extends State<MyFilesScreen> {
  late Future<List<PdfFileModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = FileService.listSavedPdfs();
  }

  void _refresh() => setState(() => _future = FileService.listSavedPdfs());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Files')),
      body: FutureBuilder<List<PdfFileModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final files = snapshot.data!;
          if (files.isEmpty) return const Center(child: Text('No PDFs yet'));
          return ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              final f = files[index];
              return ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(f.name, overflow: TextOverflow.ellipsis),
                subtitle: Text(f.sizeLabel),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PdfViewerScreen(file: File(f.path))),
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'share') await FileService.shareFile(f.path);
                    if (value == 'delete') {
                      await FileService.deleteFile(f.path);
                      _refresh();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'share', child: Text('Share')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}