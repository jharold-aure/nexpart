import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/services/local_pdf_saver.dart';

class PdfViewerPage extends StatefulWidget {
  const PdfViewerPage({super.key});

  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  String? localPath;




  
  Future<void> downloadPdf() async {
    try {
        final file = await LocalPdfSaver.saveToDevice();
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("File Saved")),);
     } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved Failed")),);
    }
  }






  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final bytes = await rootBundle.load('assets/pdfs/tutorial.pdf');
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/tutorial.pdf');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    setState(() => localPath = file.path);
  }

  @override
  Widget build(BuildContext context) {
      return WillPopScope(
    onWillPop: () async => false, 
   
      child: Scaffold(
       appBar: AppBar(
        title: const Text(
          'App Manual',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: Builder(
          builder: (context) => InkWell(
            onTap: () {
              Scaffold.of(context).openDrawer();
            },
            child: const Icon(Icons.menu),
          ),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions:[
            IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            onPressed: downloadPdf
        ),
        ],
      ),
      drawer: const AppDrawer(),
      body: localPath == null
          ? const Center(child: CircularProgressIndicator())
          : PDFView(filePath: localPath),
      ),
    );
  }
}
