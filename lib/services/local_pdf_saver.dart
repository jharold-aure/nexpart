import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/constants.dart'; // contains baseUrlkey

class LocalPdfSaver {
  static const String fileName = "tutorial.pdf";

  /// Save PDF to device (Downloads folder or local storage)
  static Future<File> saveToDevice() async {
    final file = await _getLocalFile();

    // If file exists locally, just return it
    if (await file.exists()) return file;

    // Otherwise, save from assets
    final data = await rootBundle.load("assets/pdfs/$fileName");
    final bytes = data.buffer.asUint8List();
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Get the path where the file is saved
  static Future<String> getSavedFilePath() async {
    final file = await _getLocalFile();
    return file.path;
  }

  /// Download PDF from server and overwrite local copy
  // static Future<File> downloadFromServer() async {
  //   final file = await _getLocalFile();
  //   try {
  //     final response = await http.get(Uri.parse('$baseUrlkey/get-tutorial-pdf'));
  //     if (response.statusCode == 200) {
  //       final jsonData = jsonDecode(response.body);
  //       final pdfBytes = base64Decode(jsonData['data']);
  //       await file.writeAsBytes(pdfBytes, flush: true);
  //       return file;
  //     } else {
  //       throw Exception("Failed to fetch PDF from server");
  //     }
  //   } catch (e) {
  //     throw Exception("Cannot update PDF: $e");
  //   }
  // }

//   static Future<void> downloadFromServer() async {
//   final res = await http.get(Uri.parse('$baseUrl/get-tutorial-pdf'));
//   if (res.statusCode == 200) {
//     final pdfBytes = base64Decode(jsonDecode(res.body)['data']);
//     final db = await _db();
//
//     // Insert or update if already exists
//     await db.insert(
//       'pdfs',
//       {'name': 'tutorial.pdf', 'data': pdfBytes},
//       conflictAlgorithm: ConflictAlgorithm.replace, // replaces existing row
//     );
//
//   } else {
//     throw Exception("Failed to download PDF");
//   }
// }



  /// Internal helper to get local file reference
  static Future<File> _getLocalFile() async {
    Directory dir;
    if (Platform.isAndroid) {
      if (!await Permission.manageExternalStorage.isGranted) {
        final status = await Permission.manageExternalStorage.request();
        if (!status.isGranted) throw Exception("Storage permission denied");
      }
      dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) await dir.create(recursive: true);
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    return File('${dir.path}/$fileName');
  }
}
