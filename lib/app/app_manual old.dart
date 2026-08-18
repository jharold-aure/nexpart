// import 'package:flutter/material.dart';
// import 'dart:io';
// import 'package:my_app/app_drawer.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:my_app/services/local_pdf_saver.dart';

// class PdfDownloadPage extends StatefulWidget {
//   const PdfDownloadPage({super.key});

//   @override
//   State<PdfDownloadPage> createState() => _PdfDownloadPageState();
// }

// class _PdfDownloadPageState extends State<PdfDownloadPage> {
//   String status = "Not saved yet";

//   Future<void> downloadPdf() async {
//     try {
//       final file = await LocalPdfSaver.saveToDevice();
//       setState(() {
//         status = "✅ PDF saved locally at:\n${file.path}";
//       });
//     } catch (e) {
//       setState(() {
//         status = "❌ Error: $e";
//       });
//      }
//   }

//  Future<void> updatePdf() async {
//     try {
//     print("Update button pressed");
//       final getfile = await LocalPdfSaver.downloadFromServer();
//         setState(() {
//         status = "✅ PDF Updated";
//       });
//        }catch (e) {
//     setState(() {
//       status = "❌ Error: $e";
//     });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'App Manual',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//         leading: Builder(
//           builder: (context) => InkWell(
//             onTap: () {
//               Scaffold.of(context).openDrawer();
//             },
//             child: const Icon(Icons.menu),
//           ),
//         ),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       drawer: const AppDrawer(),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(
//               Icons.picture_as_pdf,
//               size: 100,
//               color: Colors.redAccent,
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               "Download and Update Tutorial PDF",
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 18),
//             ),
//             const SizedBox(height: 40),

//             /// Status Text
//             Text(
//               status,
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontSize: 14, color: Colors.black54),
//             ),
//             const SizedBox(height: 30),

//             /// Download Button
//             ElevatedButton.icon(
//               onPressed: downloadPdf,
//               icon: const Icon(Icons.download),
//               label: const Text("Download PDF"),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//             const SizedBox(height: 20),

//             /// Update Button
//             ElevatedButton.icon(
//               onPressed: updatePdf,
//               icon: const Icon(Icons.update),
//               label: const Text("Update PDF"),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//                 backgroundColor: Colors.orange,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
