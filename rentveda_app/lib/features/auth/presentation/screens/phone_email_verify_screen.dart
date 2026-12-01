import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_email_auth/phone_email_auth.dart';
import '../../../../core/theme/app_colors.dart';

class PhoneEmailVerifyScreen extends StatefulWidget {
  final String mobileNo;

  const PhoneEmailVerifyScreen({
    super.key,
    required this.mobileNo,
  });

  @override
  State<PhoneEmailVerifyScreen> createState() => _PhoneEmailVerifyScreenState();
}

class _PhoneEmailVerifyScreenState extends State<PhoneEmailVerifyScreen> {
  static const String _fallbackClientId = '17256383996208663558';

  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;
  bool _handlerRegistered = false;
  bool _popped = false;

  void _registerTokenHandler(InAppWebViewController controller) {
    if (_handlerRegistered) return;
    _handlerRegistered = true;
    controller.addJavaScriptHandler(
      handlerName: AppConstant.sendTokenToApp,
      callback: (arguments) {
        if (_popped || !mounted || arguments.isEmpty) return;
        String? accessToken;
        final first = arguments.first;
        if (first is Map) {
          accessToken = first[AppConstant.accessTokenn]?.toString() ??
              first['access_token']?.toString();
        } else {
          try {
            final model = LoginModel.fromJson(first);
            accessToken = model.accessTokenn;
          } catch (_) {}
        }
        if (accessToken != null && accessToken.isNotEmpty) {
          _popped = true;
          Navigator.of(context).pop(accessToken);
        }
      },
    );
  }

  Future<void> _loadAuthUrl(InAppWebViewController controller) async {
    String clientId = _fallbackClientId;
    String? deviceId;
    try {
      final phoneEmail = PhoneEmail();
      if (phoneEmail.clientId.isNotEmpty) {
        clientId = phoneEmail.clientId;
      }
      if (phoneEmail.deviceId != null && phoneEmail.deviceId!.isNotEmpty) {
        deviceId = phoneEmail.deviceId;
      } else {
        deviceId = await PhoneEmail.getUDID();
      }
    } catch (_) {
      try {
        deviceId = await PhoneEmail.getUDID();
      } catch (_) {}
    }

    final authUrl =
        '${AppConstant.authUrl}?${AppConstant.clientId}=$clientId'
        '&${AppConstant.device}=${deviceId ?? ""}'
        '&${AppConstant.authType}=5';

    await controller.loadUrl(urlRequest: URLRequest(url: WebUri(authUrl)));
  }

  Future<void> _prefillPhoneNumber(InAppWebViewController controller) async {
    final cleanMobile = widget.mobileNo.replaceAll(RegExp(r'\D'), '');
    if (cleanMobile.length != 10) return;
    try {
      await controller.evaluateJavascript(source: '''
        (function() {
          try {
            var inputs = document.querySelectorAll('input[type="tel"], input[type="number"], input[name*="phone"], input[id*="phone"], input[placeholder*="Phone"], input[placeholder*="Mobile"]');
            for (var i = 0; i < inputs.length; i++) {
              var inp = inputs[i];
              if (!inp.value) {
                var setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, "value").set;
                setter.call(inp, "$cleanMobile");
                inp.dispatchEvent(new Event('input', { bubbles: true }));
                inp.dispatchEvent(new Event('change', { bubbles: true }));
              }
            }
          } catch(e) {}
        })();
      ''');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final cleanMobile = widget.mobileNo.trim();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr('verify_otp'),
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
      ),
      body: Column(
        children: [
          if (cleanMobile.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryGoldBg,
                border: Border(
                  bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.primaryGold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${tr('mobileNumber')}: +91 $cleanMobile',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                InAppWebView(
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    mediaPlaybackRequiresUserGesture: false,
                    cacheEnabled: true,
                    allowsInlineMediaPlayback: true,
                  ),
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                    _registerTokenHandler(controller);
                    _loadAuthUrl(controller);
                  },
                  onLoadStart: (controller, url) {
                    _registerTokenHandler(controller);
                    if (mounted) {
                      setState(() {
                        _isLoading = true;
                        _hasError = false;
                      });
                    }
                  },
                  onLoadStop: (controller, url) async {
                    await _prefillPhoneNumber(controller);
                    if (mounted) {
                      setState(() => _isLoading = false);
                    }
                  },
                  onReceivedError: (controller, request, error) {
                    if (request.isForMainFrame == true && mounted) {
                      setState(() {
                        _isLoading = false;
                        _hasError = true;
                      });
                    }
                  },
                ),
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                if (_hasError)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.primaryGold),
                          const SizedBox(height: 12),
                          Text(
                            tr('general_error'),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (_webViewController != null) {
                                setState(() {
                                  _isLoading = true;
                                  _hasError = false;
                                });
                                _loadAuthUrl(_webViewController!);
                              }
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(tr('retryBtn')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textMain,
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
