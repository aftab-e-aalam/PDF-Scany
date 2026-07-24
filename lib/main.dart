import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';

void main() {
  runApp(const StudentPdfToolkit());
}

class StudentPdfToolkit extends StatelessWidget {
  const StudentPdfToolkit({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Student PDF Toolkit",
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
