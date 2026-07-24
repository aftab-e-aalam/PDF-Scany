import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/file_service.dart';
import '../../services/pdf_service.dart';
import '../viewer/pdf_viewer_screen.dart';

class CompressPdfScreen extends StatefulWidget {
  const CompressPdfScreen({super.key});

  @override
  State<CompressPdfScreen> createState() => _CompressPdfScreenState();
}

class _CompressPdfScreenState extends State<CompressPdfScreen> {
  File? _pdf;
  bool _working = false;

  Future<void> _pickPdf() async {
    final picked = await FileService.pickSinglePdf();
    if (picked != null) setState(() => _pdf = picked);
  }

  Future<void> _compress() async {
    if (_pdf == null) return;
    setState(() => _working = true);
    try {
      final originalSize = await _pdf!.length();
      final bytes = await PdfService.compressPdf(_pdf!);
      final name = 'Compressed_${DateTime.now().millisecondsSinceEpoch}';
      final file = await FileService.savePdf(bytes, name);
      final newSize = await file.length();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${(originalSize / 1024).toStringAsFixed(0)} KB → ${(newSize / 1024).toStringAsFixed(0)} KB')),
      );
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
      appBar: AppBar(title: const Text('Compress PDF')),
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
            const SizedBox(height: 24),
            const Text(
              'This reduces internal PDF structure size. Scanned/image-heavy PDFs shrink less — real image recompression can come in a later update.',
              style: TextStyle(color: Colors.grey),
            ),
            const Spacer(),
            FilledButton(
              onPressed: (_pdf == null || _working) ? null : _compress,
              child: _working
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Compress'),
            ),
          ],
        ),
      ),
    );
  }
}