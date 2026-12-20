import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class FileDownloadHelper {
  static const _channel = MethodChannel('com.rentveda.app/file_downloader');

  /// Saves [bytes] directly into Android's public Downloads folder.
  /// Returns true if successfully saved to Downloads.
  static Future<bool> saveToDownloads({
    required Uint8List bytes,
    required String fileName,
    String mimeType = 'application/pdf',
  }) async {
    if (Platform.isAndroid) {
      try {
        final result = await _channel.invokeMethod<String>('saveToDownloads', {
          'bytes': bytes,
          'fileName': fileName,
          'mimeType': mimeType,
        });
        if (result != null && result.isNotEmpty) {
          return true;
        }
      } catch (_) {}
    }

    // iOS or Desktop fallback
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);
      await Printing.sharePdf(bytes: bytes, filename: fileName);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Saves an existing file from [filePath] into Android's public Downloads folder.
  static Future<bool> saveExistingFileToDownloads({
    required String filePath,
    required String fileName,
    String mimeType = 'image/png',
  }) async {
    if (Platform.isAndroid) {
      try {
        final result = await _channel.invokeMethod<String>('saveToDownloads', {
          'filePath': filePath,
          'fileName': fileName,
          'mimeType': mimeType,
        });
        if (result != null && result.isNotEmpty) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
