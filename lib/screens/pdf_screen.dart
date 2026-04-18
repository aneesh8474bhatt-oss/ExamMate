import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfScreen extends StatelessWidget {
  final String pdfPath;
  final int startPage;
  final int endPage;

  const PdfScreen({
    super.key,
    required this.pdfPath,
    required this.startPage,
    required this.endPage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pages $startPage - $endPage"),
      ),
      body: SfPdfViewer.asset(
        pdfPath,
        initialPageNumber: startPage, // 🔥 start yaha se
      ),
    );
  }
}