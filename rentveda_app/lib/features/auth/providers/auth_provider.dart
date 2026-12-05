import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/notification_service.dart';

// State definition for Auth
class AuthState {
  final bool isLoading;
  final String? error;
  final bool otpSent;
  final bool otpVerified;

  AuthState({
    this.isLoading = false,
    this.error,
    this.otpSent = false,
    this.otpVerified = false,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? otpSent,
    bool? otpVerified,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      otpSent: otpSent ?? this.otpSent,
      otpVerified: otpVerified ?? this.otpVerified,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  static const String _phoneEmailClientId = '17256383996208663558';
  static const Set<String> _demoTestNumbers = {'9876543210', '9999999999', '1234567890'};

  final ApiClient apiClient;
  String? _phoneEmailCookie;
  bool _phoneEmailFlagNameExist = true;
  String _phoneEmailAllowAuthName = '1';

  AuthNotifier(this.apiClient) : super(AuthState());

  void resetOtp() {
    _phoneEmailCookie = null;
    state = state.copyWith(otpSent: false, otpVerified: false);
  }

  Map<String, dynamic> _parseJsonBody(dynamic raw) {
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is String && raw.trim().isNotEmpty) {
      final decoded = jsonDecode(raw.trim());
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    }
    return {};
  }

  // ─── LOGIN (Email/Password Fallback) ───
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final idToken = await userCredential.user?.getIdToken();

      if (idToken == null) {
        state = state.copyWith(isLoading: false, error: 'Failed to get auth token');
        return false;
      }

      final response = await apiClient.dio.post('/auth/login', data: {
        'idToken': idToken,
      });

      if (response.statusCode == 200 && response.data != null) {
        final token = response.data['token'];
        if (token != null) {
          await apiClient.secureStorage.write(key: 'token', value: token);
        }
        final userData = response.data['user'];
        if (userData != null && userData['uid'] != null) {
          await apiClient.secureStorage.write(key: 'uid', value: userData['uid']);
        }
        NotificationService().syncFcmToken();
        state = state.copyWith(isLoading: false);
        return true;
      }
      state = state.copyWith(isLoading: false, error: 'Login failed');
      return false;
    } on FirebaseAuthException catch (e) {
      String errorMsg;
      if (e.code == 'user-not-found') {
        errorMsg = 'No user found with this email';
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMsg = 'Invalid email or password';
      } else {
        errorMsg = e.message ?? 'Authentication failed';
      }
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? e.response?.data['message'] ?? 'Server error')
          : 'Server error';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ─── PHONE LOGIN (Mobile + OTP or Mobile + Password) ───
  Future<bool> loginWithPhone({
    required String mobileNo,
    String? otp,
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.dio.post('/auth/phone-login', data: {
        'mobileNo': mobileNo.trim(),
        if (otp != null && otp.isNotEmpty) 'otp': otp.trim(),
        if (password != null && password.isNotEmpty) 'password': password,
      });

      if (response.statusCode == 200 && response.data?['success'] == true) {
        final token = response.data['token'];
        if (token != null) {
          await apiClient.secureStorage.write(key: 'token', value: token);
        }
        final userData = response.data['user'];
        if (userData != null && userData['uid'] != null) {
          await apiClient.secureStorage.write(key: 'uid', value: userData['uid']);
        }

        NotificationService().syncFcmToken();

        // Authenticate Firebase with custom token if available
        final customToken = response.data['customToken'];
        if (customToken != null) {
          try {
            await FirebaseAuth.instance.signInWithCustomToken(customToken);
          } catch (fbErr) {
            debugPrint('Firebase custom token signin note: $fbErr');
          }
        }

        state = state.copyWith(isLoading: false);
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: response.data?['error'] ?? 'Login failed',
      );
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'Login failed')
          : 'Server error';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ─── RESOLVE PHONE.EMAIL ACCESS TOKEN & COMPLETE LOGIN OR SIGNUP ───
  Future<bool> completeAuthWithPhoneEmailToken({
    required String accessToken,
    required bool isSignup,
    String? username,
    String? companyName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final peDio = Dio();
      final peResp = await peDio.post(
        'https://eapi.phone.email/getuser',
        data: {
          'access_token': accessToken,
          'client_id': '17256383996208663558',
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final peData = peResp.data;
      if (peData is! Map || peData['status'] != 200) {
        state = state.copyWith(
          isLoading: false,
          error: (peData is Map ? peData['message']?.toString() : null) ??
              'Phone verification failed',
        );
        return false;
      }

      String cleanMobile =
          (peData['phone_no'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
      if (cleanMobile.length > 10 && cleanMobile.startsWith('91')) {
        cleanMobile = cleanMobile.substring(2);
      }

      if (cleanMobile.length != 10) {
        state = state.copyWith(
          isLoading: false,
          error: 'Valid 10-digit mobile number could not be verified',
        );
        return false;
      }

      if (isSignup) {
        return await signupWithPhone(
          mobileNo: cleanMobile,
          username: (username != null && username.trim().isNotEmpty)
              ? username.trim()
              : 'User_${cleanMobile.substring(cleanMobile.length - 4)}',
          companyName: companyName?.trim(),
          otp: 'PHONE_EMAIL_VERIFIED',
        );
      } else {
        return await loginWithPhone(
          mobileNo: cleanMobile,
          otp: 'PHONE_EMAIL_VERIFIED',
        );
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'Phone verification failed')
          : 'Phone verification failed';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ─── PHONE.EMAIL AUTH (1-Tap Verified Mobile Auth) ───
  Future<bool> loginWithPhoneEmail({
    String? accessToken,
    String? userJsonUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.dio.post('/auth/phone-email-login', data: {
        if (accessToken != null && accessToken.isNotEmpty) 'accessToken': accessToken,
        if (userJsonUrl != null && userJsonUrl.isNotEmpty) 'user_json_url': userJsonUrl,
      });

      if (response.statusCode == 200 && response.data?['success'] == true) {
        final token = response.data['token'];
        if (token != null) {
          await apiClient.secureStorage.write(key: 'token', value: token);
        }
        final userData = response.data['user'];
        if (userData != null && userData['uid'] != null) {
          await apiClient.secureStorage.write(key: 'uid', value: userData['uid']);
        }

        NotificationService().syncFcmToken();

        final customToken = response.data['customToken'];
        if (customToken != null) {
          try {
            await FirebaseAuth.instance.signInWithCustomToken(customToken);
          } catch (fbErr) {
            debugPrint('Firebase custom token signin note: $fbErr');
          }
        }

        state = state.copyWith(isLoading: false);
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: response.data?['error'] ?? 'Phone verification failed',
      );
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'Phone verification failed')
          : 'Server error';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ─── PHONE SIGNUP (Name + Mobile + OTP + Company) ───
  Future<bool> signupWithPhone({
    required String mobileNo,
    required String username,
    String? companyName,
    String? password,
    String? otp,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.dio.post('/auth/phone-signup', data: {
        'mobileNo': mobileNo.trim(),
        'username': username.trim(),
        'companyName': companyName?.trim() ?? '',
        if (password != null && password.isNotEmpty) 'password': password,
        if (otp != null && otp.isNotEmpty) 'otp': otp.trim(),
      });

      if (response.statusCode == 201 && response.data?['success'] == true) {
        final token = response.data['token'];
        if (token != null) {
          await apiClient.secureStorage.write(key: 'token', value: token);
        }
        final userData = response.data['user'] ?? response.data['registeredUser'];
        if (userData != null && userData['uid'] != null) {
          await apiClient.secureStorage.write(key: 'uid', value: userData['uid']);
        }

        NotificationService().syncFcmToken();

        final customToken = response.data['customToken'];
        if (customToken != null) {
          try {
            await FirebaseAuth.instance.signInWithCustomToken(customToken);
          } catch (fbErr) {
            debugPrint('Firebase custom token signin note: $fbErr');
          }
        }

        state = state.copyWith(isLoading: false, otpSent: false, otpVerified: false);
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: response.data?['error'] ?? 'Failed to create account',
      );
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'Failed to create account')
          : 'Server error';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // ─── SEND OTP (Phone.Email for real mobile numbers, backend for email/demo) ───
  Future<bool> sendOtp(String target) async {
    state = state.copyWith(isLoading: true, error: null);
    final cleanTarget = target.trim();
    final isEmail = cleanTarget.contains('@');

    try {
      if (isEmail || _demoTestNumbers.contains(cleanTarget)) {
        final response = await apiClient.dio.post('/otp/send-otp', data: {
          if (isEmail) 'email': cleanTarget else 'mobileNo': cleanTarget,
        });
        if (response.data['success'] == true) {
          state = state.copyWith(isLoading: false, otpSent: true);
          return true;
        }
        state = state.copyWith(isLoading: false, error: tr('otpSendFail'));
        return false;
      }

      // Real Indian mobile number -> send FREE real OTP directly via Phone.Email
      final peDio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ));
      final resp = await peDio.post(
        'https://auth.phone.email/submit-login',
        data: {
          'phone_country': '+91',
          'phone_no': cleanTarget,
          'client_id': _phoneEmailClientId,
          'redirect_url': '',
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final setCookies = resp.headers['set-cookie'];
      if (setCookies != null && setCookies.isNotEmpty) {
        _phoneEmailCookie = setCookies
            .map((c) => c.split(';').first.trim())
            .where((c) => c.isNotEmpty)
            .join('; ');
      }

      final data = _parseJsonBody(resp.data);
      final flag = data['flag'];

      if (flag == 1 || flag == 2 || flag == 6) {
        _phoneEmailFlagNameExist = data['flagNameExist'] == true;
        _phoneEmailAllowAuthName =
            data['flag_allow_auth_name']?.toString() ?? '1';
        state = state.copyWith(isLoading: false, otpSent: true);
        return true;
      }

      String errMsg = tr('otpSendFail');
      if (flag == 7) {
        errMsg = 'Please retry after 3 minutes';
      } else if (flag == 5) {
        errMsg = tr('pleaseEnterMobile');
      } else if (flag == 4) {
        errMsg = 'Maximum OTP attempts reached. Try again later.';
      } else if (flag == 8) {
        errMsg = 'OTP service temporarily unavailable';
      }
      state = state.copyWith(isLoading: false, error: errMsg);
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? tr('otpSendFail'))
          : tr('otpSendFail');
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: tr('otpSendFail'));
      return false;
    }
  }

  // ─── VERIFY OTP (Phone.Email for real mobile numbers, backend for email/demo) ───
  Future<bool> verifyOtp(String target, String otp, {String? fullName}) async {
    state = state.copyWith(isLoading: true, error: null);
    final cleanTarget = target.trim();
    final isEmail = cleanTarget.contains('@');

    try {
      if (isEmail || _demoTestNumbers.contains(cleanTarget)) {
        final response = await apiClient.dio.post('/otp/verify-otp', data: {
          if (isEmail) 'email': cleanTarget else 'mobileNo': cleanTarget,
          'otp': otp.trim(),
        });
        if (response.data['success'] == true) {
          state = state.copyWith(isLoading: false, otpVerified: true);
          return true;
        }
        state = state.copyWith(isLoading: false, error: tr('invalid_otp'));
        return false;
      }

      if (_phoneEmailCookie == null || _phoneEmailCookie!.isEmpty) {
        state = state.copyWith(isLoading: false, error: tr('verificationError'));
        return false;
      }

      String fname = '';
      String lname = '';
      if (!_phoneEmailFlagNameExist) {
        final parts = (fullName ?? 'RentVeda User').trim().split(RegExp(r'\s+'));
        fname = parts.isNotEmpty && parts.first.isNotEmpty
            ? parts.first
            : 'RentVeda';
        lname = parts.length > 1 ? parts.sublist(1).join(' ') : 'User';
      }

      final peDio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ));
      final resp = await peDio.post(
        'https://auth.phone.email/verify-login',
        data: {
          'otp': otp.trim(),
          'client_id': _phoneEmailClientId,
          'device': '',
          'business_name': '',
          'redirect_url': '',
          'fname': fname,
          'lname': lname,
          'ue': _phoneEmailFlagNameExist ? '1' : '0',
          'flag_allow_auth_name': _phoneEmailAllowAuthName,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {'Cookie': _phoneEmailCookie!},
        ),
      );

      final data = _parseJsonBody(resp.data);
      if (data['flag'] == 1) {
        state = state.copyWith(isLoading: false, otpVerified: true);
        return true;
      }

      state = state.copyWith(isLoading: false, error: tr('invalid_otp'));
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? tr('invalid_otp'))
          : tr('verificationError');
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: tr('verificationError'));
      return false;
    }
  }

  // ─── CREATE ACCOUNT (Legacy Email/Password) ───
  Future<bool> createAccount({
    required String email,
    required String password,
    required String username,
    required String mobileNo,
    String? companyName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await apiClient.dio.post('/auth/complete-signup', data: {
        'email': email,
        'password': password,
        'username': username,
        'mobileNo': mobileNo,
        'companyName': companyName,
      });
      if (response.data?['success'] == true) {
        state = state.copyWith(isLoading: false, otpSent: false, otpVerified: false);
        return true;
      }
      state = state.copyWith(isLoading: false, error: 'Failed to create account');
      return false;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'Server error')
          : 'Server error';
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Connection error');
      return false;
    }
  }

  // ─── FORGOT PASSWORD ───
  Future<bool> forgotPassword(String target) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      if (target.contains('@')) {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: target);
      } else {
        await sendOtp(target);
      }
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthNotifier(apiClient);
});
