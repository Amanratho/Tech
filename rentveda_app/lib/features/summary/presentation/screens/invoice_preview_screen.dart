import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../profile/providers/profile_provider.dart';
import '../../../invoice/presentation/widgets/formal_invoice_template.dart';
import '../../../invoice/utils/invoice_share_helper.dart';

class InvoicePreviewScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> bill;

  const InvoicePreviewScreen({super.key, required this.bill});

  @override
  ConsumerState<InvoicePreviewScreen> createState() => _InvoicePreviewScreenState();
}

class _InvoicePreviewScreenState extends ConsumerState<InvoicePreviewScreen> {
  final GlobalKey _globalKey = GlobalKey();
  // Track which button is loading: null = none, 'download', 'share', 'whatsapp'
  String? _activeAction;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileState = ref.read(profileProvider);
      if (profileState.userData == null) {
        ref.read(profileProvider.notifier).fetchProfile();
      }
    });
  }

  Future<void> _handleDownload() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'download');
    await InvoiceShareHelper.downloadInvoice(
      boundaryKey: _globalKey,
      entryData: widget.bill,
    );
    if (mounted) setState(() => _activeAction = null);
  }

  Future<void> _handleShare() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'share');
    final profileState = ref.read(profileProvider);
    final machineName = widget.bill['machineName']?.toString() ?? 'Rental Service';
    await InvoiceShareHelper.shareInvoiceGeneral(
      boundaryKey: _globalKey,
      entryData: widget.bill,
      machineName: machineName,
      userData: profileState.userData,
      customText: tr(
        'invoiceShareText',
        namedArgs: {'customer': widget.bill['customerName'] ?? 'Customer'},
      ),
    );
    if (mounted) setState(() => _activeAction = null);
  }

  Future<void> _handleWhatsApp() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'whatsapp');
    final profileState = ref.read(profileProvider);
    final machineName = widget.bill['machineName']?.toString() ?? 'Rental Service';
    await InvoiceShareHelper.shareInvoiceToWhatsApp(
      boundaryKey: _globalKey,
      entryData: widget.bill,
      machineName: machineName,
      userData: profileState.userData,
    );
    if (mounted) setState(() => _activeAction = null);
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);
    final userData = profileState.userData;

    final machineName = widget.bill['machineName']?.toString() ?? 'Rental Service';
    final rawDate = widget.bill['createdAt']?.toString() ?? DateTime.now().toIso8601String();
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(rawDate);
    } catch (_) {
      parsedDate = DateTime.now();
    }
    final formattedDate = DateFormat('dd MMM yyyy').format(parsedDate);

    final paidAmount = (widget.bill['paidAmount'] ?? 0).toDouble();
    final pendingAmount = (widget.bill['pendingAmount'] ?? 0).toDouble();
    final totalAmount = paidAmount + pendingAmount;

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: AppColors.bgMain,
        elevation: 0,
        title: Text(
          tr('invoicePreview'),
          style: AppTypography.cardHeader,
        ),
        iconTheme: const IconThemeData(color: AppColors.textMain),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Preview Area
            Expanded(
              child: InteractiveViewer(
                boundaryMargin: const EdgeInsets.all(40),
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: RepaintBoundary(
                        key: _globalKey,
                        child: Material(
                          color: Colors.white,
                          elevation: 10,
                          child: FormalInvoiceTemplate(
                            user: userData,
                            entryData: widget.bill,
                            machineName: machineName,
                            formattedDate: formattedDate,
                            totalAmount: totalAmount,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.bgSurface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  // Download
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _activeAction != null ? null : _handleDownload,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: _activeAction == 'download'
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.download, size: 18),
                                const SizedBox(width: 4),
                                Text(tr('downloadBtn'), style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Share
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _activeAction != null ? null : _handleShare,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textMain,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _activeAction == 'share'
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textMain))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.share, size: 18),
                                const SizedBox(width: 4),
                                Text(tr('shareBtn'), style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // WhatsApp
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _activeAction != null ? null : _handleWhatsApp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _activeAction == 'whatsapp'
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.chat, size: 18),
                                const SizedBox(width: 4),
                                Text(tr('whatsappBtn'), style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
