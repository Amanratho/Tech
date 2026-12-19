import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_download_helper.dart';

/// Shared helper for rendering, downloading, and sharing invoice bill images
/// across both newly created entries and viewed/edited bills.
class InvoiceShareHelper {
  static const MethodChannel _whatsAppChannel =
      MethodChannel('com.rentveda.app/whatsapp_share');

  /// Builds a sanitized PNG filename for an invoice, preserving edit suffixes.
  static String buildFileName(Map<String, dynamic> entryData) {
    final customer = entryData['customerName']?.toString().trim() ?? '';
    final sanitized = customer
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    final cleanCustomer = sanitized.isNotEmpty ? sanitized : 'Customer';

    final dateRaw = entryData['createdAt'] ?? entryData['date'];
    final date = dateRaw != null
        ? DateTime.tryParse(dateRaw.toString()) ?? DateTime.now()
        : DateTime.now();
    final dateStr = DateFormat('dd-MM-yyyy').format(date);

    final editCountNum = entryData['editCount'] as num?;
    final createdParsed = entryData['createdAt'] != null
        ? DateTime.tryParse(entryData['createdAt'].toString())
        : null;
    final updatedParsed = entryData['updatedAt'] != null
        ? DateTime.tryParse(entryData['updatedAt'].toString())
        : null;
    final hasUpdatedGap = createdParsed != null &&
        updatedParsed != null &&
        updatedParsed.difference(createdParsed).inSeconds.abs() > 60;

    final isEdited = entryData['isEdited'] == true ||
        (editCountNum != null && editCountNum > 0) ||
        hasUpdatedGap;
    final editCount = editCountNum?.toInt() ?? (isEdited ? 1 : 0);

    var versionSuffix = '';
    if (isEdited) {
      versionSuffix = editCount > 1 ? '_Edited_v$editCount' : '_Edited';
    }

    return '${cleanCustomer}_$dateStr$versionSuffix.png';
  }

  /// Captures the invoice widget bound to [boundaryKey] as a PNG file in temp storage.
  static Future<File?> captureInvoiceImage(
    GlobalKey boundaryKey,
    Map<String, dynamic> entryData,
  ) async {
    try {
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        return null;
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final pngBytes = byteData.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final fileName = buildFileName(entryData);
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(pngBytes);
      return file;
    } catch (e) {
      debugPrint('Error generating invoice image: $e');
      return null;
    }
  }

  /// Normalizes a customer phone number to digits-only format (`91XXXXXXXXXX`)
  /// for WhatsApp direct `jid` targeting, or returns an empty string if invalid.
  static String normalizeWhatsAppPhone(Map<String, dynamic> entryData) {
    final raw = (entryData['mobileNumber'] ?? entryData['customerMobile'] ?? '')
        .toString()
        .trim();
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0') && digits.length > 10) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
    }
    if (digits.length == 10) {
      return '91$digits';
    }
    if (digits.length >= 11 && digits.length <= 15) {
      return digits;
    }
    return '';
  }

  /// Formats the localized WhatsApp caption for an invoice.
  static String buildWhatsAppMessage({
    required Map<String, dynamic> entryData,
    required String machineName,
    Map<String, dynamic>? userData,
  }) {
    final customerName = entryData['customerName']?.toString().trim();
    final effectiveCustomer =
        (customerName != null && customerName.isNotEmpty) ? customerName : 'Customer';

    final companyRaw = userData?['companyName']?.toString().trim();
    final usernameRaw = userData?['username']?.toString().trim();
    final companyName = (companyRaw != null && companyRaw.isNotEmpty)
        ? companyRaw
        : ((usernameRaw != null && usernameRaw.isNotEmpty)
            ? usernameRaw
            : 'Our Company');

    final jobWorkRaw = entryData['jobWork']?.toString().trim();
    final jobWork = (jobWorkRaw != null && jobWorkRaw.isNotEmpty) ? jobWorkRaw : 'N/A';
    final pendingAmount = entryData['pendingAmount'] ?? 0;

    return tr('whatsappInvoiceGreeting', namedArgs: {'customer': effectiveCustomer}) +
        tr('whatsappInvoiceBody', namedArgs: {
          'companyName': companyName,
          'machineName': machineName,
          'jobWork': jobWork,
          'pendingAmount': pendingAmount.toString(),
        });
  }

  /// Saves the rendered invoice PNG to the device's Downloads folder.
  static Future<void> downloadInvoice({
    required GlobalKey boundaryKey,
    required Map<String, dynamic> entryData,
  }) async {
    final file = await captureInvoiceImage(boundaryKey, entryData);
    if (file == null) {
      Fluttertoast.showToast(
        msg: tr('invoiceGenerateFailed'),
        backgroundColor: AppColors.danger,
      );
      return;
    }

    try {
      final fileName = file.path.split(RegExp(r'[/\\]')).last;
      final saved = await FileDownloadHelper.saveExistingFileToDownloads(
        filePath: file.path,
        fileName: fileName,
        mimeType: 'image/png',
      );

      if (!saved) {
        final downloadDir = await getApplicationDocumentsDirectory();
        await file.copy('${downloadDir.path}/$fileName');
      }

      Fluttertoast.showToast(
        msg: tr('invoiceSavedSuccess'),
        backgroundColor: AppColors.successDark,
      );
    } catch (e) {
      debugPrint('Failed to save invoice: $e');
      Fluttertoast.showToast(
        msg: tr('invoiceSaveFailed'),
        backgroundColor: AppColors.danger,
      );
    }
  }

  /// Opens the system share sheet with the invoice PNG and formatted caption.
  static Future<void> shareInvoiceGeneral({
    required GlobalKey boundaryKey,
    required Map<String, dynamic> entryData,
    required String machineName,
    Map<String, dynamic>? userData,
    String? customText,
  }) async {
    final file = await captureInvoiceImage(boundaryKey, entryData);
    if (file == null) {
      Fluttertoast.showToast(
        msg: tr('invoiceGenerateFailed'),
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final text = customText ??
        buildWhatsAppMessage(
          entryData: entryData,
          machineName: machineName,
          userData: userData,
        );

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: text,
      ),
    );
  }

  /// Shares the rendered invoice PNG directly to WhatsApp / WhatsApp Business.
  /// Falls back to the system share sheet if neither WhatsApp variant is installed.
  static Future<void> shareInvoiceToWhatsApp({
    required GlobalKey boundaryKey,
    required Map<String, dynamic> entryData,
    required String machineName,
    Map<String, dynamic>? userData,
  }) async {
    final file = await captureInvoiceImage(boundaryKey, entryData);
    if (file == null) {
      Fluttertoast.showToast(
        msg: tr('invoiceGenerateFailed'),
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final message = buildWhatsAppMessage(
      entryData: entryData,
      machineName: machineName,
      userData: userData,
    );

    final phone = normalizeWhatsAppPhone(entryData);

    try {
      if (Platform.isAndroid) {
        await _whatsAppChannel.invokeMethod('shareImageToWhatsApp', {
          'filePath': file.path,
          'text': message,
          'phone': phone,
        });
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: message,
        ),
      );
    } on PlatformException catch (e) {
      debugPrint('WhatsApp native share error (${e.code}): ${e.message}');
      if (e.code == 'WHATSAPP_NOT_INSTALLED') {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            text: message,
          ),
        );
      } else {
        Fluttertoast.showToast(
          msg: tr('whatsappShareFailed'),
          backgroundColor: AppColors.danger,
        );
      }
    } catch (e) {
      debugPrint('Failed to share invoice via WhatsApp: $e');
      Fluttertoast.showToast(
        msg: tr('whatsappShareFailed'),
        backgroundColor: AppColors.danger,
      );
    }
  }
}
