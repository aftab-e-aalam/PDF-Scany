import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/file_service.dart';
import '../../services/pdf_service.dart';
import '../viewer/pdf_viewer_screen.dart';

class ImageToPdfScreen extends StatefulWidget {
  const ImageToPdfScreen({super.key});

  @override
  State<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends State<ImageToPdfScreen> {
  final List<File> _images = [];
  bool _working = false;

  Future<void> _pickImages() async {
    final picked = await FileService.pickImages();
    setState(() => _images.addAll(picked));
  }

  Future<void> _convert() async {
    if (_images.isEmpty) return;
    setState(() => _working = true);
    try {
      final bytes = await PdfService.imagesToPdf(_images);
      final name = 'ImageToPdf_${DateTime.now().millisecondsSinceEpoch}';
      final file = await FileService.savePdf(bytes, name);
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => PdfViewerScreen(file: file)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image to PDF')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickImages,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Add images'),
      ),
      body: _images.isEmpty
          ? const Center(child: Text('Add images to build a PDF'))
          : Column(
              children: [
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: _images.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = _images.removeAt(oldIndex);
                        _images.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final img = _images[index];
                      return ListTile(
                        key: ValueKey(img.path),
                        leading: Image.file(img, width: 48, height: 48, fit: BoxFit.cover),
                        title: Text(img.uri.pathSegments.last, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _images.removeAt(index)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _working ? null : _convert,
                      child: _working
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text('Create PDF (${_images.length} pages)'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}