import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/file_service.dart';
import '../../services/pdf_service.dart';
import '../viewer/pdf_viewer_screen.dart';

class MergePdfScreen extends StatefulWidget {
  const MergePdfScreen({super.key});

  @override
  State<MergePdfScreen> createState() => _MergePdfScreenState();
}

class _MergePdfScreenState extends State<MergePdfScreen> {
  final List<File> _pdfs = [];
  bool _working = false;

  Future<void> _pickPdfs() async {
    final picked = await FileService.pickMultiplePdfs();
    setState(() => _pdfs.addAll(picked));
  }

  Future<void> _merge() async {
    if (_pdfs.length < 2) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Add at least 2 PDFs to merge')));
      return;
    }
    setState(() => _working = true);
    try {
      final bytes = await PdfService.mergePdfs(_pdfs);
      final name = 'Merged_${DateTime.now().millisecondsSinceEpoch}';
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
      appBar: AppBar(title: const Text('Merge PDFs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickPdfs,
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: const Text('Add PDFs'),
      ),
      body: _pdfs.isEmpty
          ? const Center(child: Text('Add 2 or more PDFs, in the order you want them merged'))
          : Column(
              children: [
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: _pdfs.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = _pdfs.removeAt(oldIndex);
                        _pdfs.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final f = _pdfs[index];
                      return ListTile(
                        key: ValueKey(f.path),
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text(f.uri.pathSegments.last, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _pdfs.removeAt(index)),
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
                      onPressed: _working ? null : _merge,
                      child: _working
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text('Merge ${_pdfs.length} PDFs'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}