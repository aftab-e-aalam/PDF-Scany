import 'package:flutter/material.dart';
import '../../shared/widgets/tool_card.dart';
import '../image_to_pdf/image_to_pdf_screen.dart';
import '../merge/merge_pdf_screen.dart';
import '../split/split_pdf_screen.dart';
import '../compress/compress_pdf_screen.dart';
import '../files/my_files_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student PDF Toolkit"), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Hello, Aftab 👋", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Choose a tool", style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 25),
              Expanded(
                child: ListView(
                  children: [
                    ToolCard(
                      icon: Icons.image_outlined,
                      title: "Image to PDF",
                      onTap: () => _push(context, const ImageToPdfScreen()),
                    ),
                    ToolCard(
                      icon: Icons.merge_type,
                      title: "Merge PDFs",
                      onTap: () => _push(context, const MergePdfScreen()),
                    ),
                    ToolCard(
                      icon: Icons.call_split,
                      title: "Split PDF",
                      onTap: () => _push(context, const SplitPdfScreen()),
                    ),
                    ToolCard(
                      icon: Icons.compress,
                      title: "Compress PDF",
                      onTap: () => _push(context, const CompressPdfScreen()),
                    ),
                    ToolCard(
                      icon: Icons.folder_open,
                      title: "My Files",
                      onTap: () => _push(context, const MyFilesScreen()),
                    ),
                    ToolCard(
                      icon: Icons.document_scanner,
                      title: "Scan Document",
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Coming in the next update')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}