import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../services/file_service.dart';
import '../../services/pdf_service.dart';
import '../files/my_files_screen.dart';

class SplitPdfScreen extends StatefulWidget {
  const SplitPdfScreen({super.key});

  @override
  State<SplitPdfScreen> createState() => _SplitPdfScreenState();
}

class _SplitPdfScreenState extends State<SplitPdfScreen> {
  File? _pdf;
  int? _pageCount;
  bool _working = false;

  Future<void> _pickPdf() async {
    final picked = await FileService.pickSinglePdf();
    if (picked == null) return;
    final doc = PdfDocument(inputBytes: picked.readAsBytesSync());
    final count = doc.pages.count;
    doc.dispose();
    setState(() {
      _pdf = picked;
      _pageCount = count;
    });
  }

  Future<void> _split() async {
    if (_pdf == null) return;
    setState(() => _working = true);
    try {
      final baseName = _pdf!.uri.pathSegments.last.replaceAll('.pdf', '');
      final pages = await PdfService.splitPdf(_pdf!, baseName);
      for (final entry in pages) {
        await FileService.savePdf(entry.value, entry.key);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Split into ${pages.length} files — saved to My Files')),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MyFilesScreen()));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Split PDF')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: _pickPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(_pdf == null ? 'Choose a PDF' : _pdf!.uri.pathSegments.last),
            ),
            const SizedBox(height: 16),
            if (_pageCount != null)
              Text('This PDF has $_pageCount pages. Each page will be saved as its own PDF.'),
            const Spacer(),
            FilledButton(
              onPressed: (_pdf == null || _working) ? null : _split,
              child: _working
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Split into pages'),
            ),
          ],
        ),
      ),
    );
  }
}