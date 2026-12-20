import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/network/api_client.dart';
import '../../utils/invoice_share_helper.dart';
import '../widgets/formal_invoice_template.dart';

class InvoiceScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> extra;
  
  const InvoiceScreen({super.key, required this.extra});

  @override
  ConsumerState<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends ConsumerState<InvoiceScreen> {
  late Map<String, dynamic> _entryData;
  late String _machineName;
  
  Map<String, dynamic>? _user;
  final GlobalKey _invoiceKey = GlobalKey();
  // Track which button is loading: null = none, 'download', 'share', 'whatsapp'
  String? _activeAction;
  
  @override
  void initState() {
    super.initState();
    _entryData = widget.extra['entryData'] ?? {};
    _machineName = widget.extra['machineName'] ?? 'Machine';
    
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    try {
      final apiClient = ref.read(apiClientProvider);
      final uid = await apiClient.secureStorage.read(key: 'uid');
      if (uid != null) {
        final response = await apiClient.dio.get('/users/$uid');
        if (mounted) {
          setState(() {
            _user = response.data;
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch user profile in Invoice: $e');
    }
  }

  Future<void> _handleDownload() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'download');
    await InvoiceShareHelper.downloadInvoice(
      boundaryKey: _invoiceKey,
      entryData: _entryData,
    );
    if (mounted) setState(() => _activeAction = null);
  }

  Future<void> _handleShare() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'share');
    await InvoiceShareHelper.shareInvoiceGeneral(
      boundaryKey: _invoiceKey,
      entryData: _entryData,
      machineName: _machineName,
      userData: _user,
    );
    if (mounted) setState(() => _activeAction = null);
  }

  Future<void> _handleWhatsApp() async {
    if (_activeAction != null) return;
    setState(() => _activeAction = 'whatsapp');
    await InvoiceShareHelper.shareInvoiceToWhatsApp(
      boundaryKey: _invoiceKey,
      entryData: _entryData,
      machineName: _machineName,
      userData: _user,
    );
    if (mounted) setState(() => _activeAction = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_entryData.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
        body: Center(child: Text(tr('noDataFound'), style: AppTypography.bodySecondary)),
      );
    }

    final currentDate = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy').format(currentDate);
    final totalAmount = (double.tryParse(_entryData['paidAmount'].toString()) ?? 0) + 
                        (double.tryParse(_entryData['pendingAmount'].toString()) ?? 0);

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: AppColors.bgMain,
        elevation: 0,
        title: Text(
          tr('invoiceGenerated'),
          style: AppTypography.cardHeader,
        ),
        iconTheme: const IconThemeData(color: AppColors.textMain),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Invoice Preview Area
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
                        key: _invoiceKey,
                        child: Material(
                          color: Colors.white,
                          elevation: 10,
                          child: FormalInvoiceTemplate(
                            user: _user,
                            entryData: _entryData,
                            machineName: _machineName,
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
              child: Column(
                children: [
                  Row(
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
                  const SizedBox(height: 12),
                  // Back to Home
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/home'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(tr('backToHome'), style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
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
