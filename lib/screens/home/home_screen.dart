import 'package:flutter/material.dart';
import '../../shared/widgets/tool_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student PDF Toolkit"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hello, Aftab 👋",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Choose a tool",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 25),

              Expanded(
                child: ListView(
                  children: [
                    ToolCard(
                      icon: Icons.document_scanner,
                      title: "Scan Document",
                      onTap: () {},
                    ),

                    ToolCard(
                      icon: Icons.merge_type,
                      title: "Merge PDFs",
                      onTap: () {},
                    ),

                    ToolCard(
                      icon: Icons.call_split,
                      title: "Split PDF",
                      onTap: () {},
                    ),

                    ToolCard(
                      icon: Icons.compress,
                      title: "Compress PDF",
                      onTap: () {},
                    ),

                    ToolCard(
                      icon: Icons.print,
                      title: "Print PDF",
                      onTap: () {},
                    ),

                    ToolCard(
                      icon: Icons.settings,
                      title: "Settings",
                      onTap: () {},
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