import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../home/providers/home_provider.dart';

class PaymentTrackingState {
  final bool isLoading;
  final String? error;
  final List<dynamic> allPayments;
  final List<Map<String, dynamic>> aggregatedUsers;

  PaymentTrackingState({
    this.isLoading = false,
    this.error,
    this.allPayments = const [],
    this.aggregatedUsers = const [],
  });

  PaymentTrackingState copyWith({
    bool? isLoading,
    String? error,
    List<dynamic>? allPayments,
    List<Map<String, dynamic>>? aggregatedUsers,
  }) {
    return PaymentTrackingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      allPayments: allPayments ?? this.allPayments,
      aggregatedUsers: aggregatedUsers ?? this.aggregatedUsers,
    );
  }
}

class PaymentTrackingNotifier extends StateNotifier<PaymentTrackingState> {
  final ApiClient apiClient;
  final Ref ref;

  PaymentTrackingNotifier(this.apiClient, this.ref) : super(PaymentTrackingState());

  Future<void> loadPayments() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final uid = await apiClient.secureStorage.read(key: 'uid');
      if (uid == null) {
        state = state.copyWith(isLoading: false, error: 'Not logged in');
        return;
      }

      final response = await apiClient.dio.post('/rentals', data: {'uid': uid});
      final payments = response.data is List ? response.data as List<dynamic> : [];

      state = state.copyWith(
        isLoading: false,
        allPayments: payments,
        aggregatedUsers: _aggregateUsers(payments),
      );
    } catch (e) {
      debugPrint('❌ [PAYMENT_TRACKING] Fetch error: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  List<Map<String, dynamic>> _aggregateUsers(List<dynamic> payments) {
    final Map<String, Map<String, dynamic>> usersMap = {};

    for (var data in payments) {
      final mobileNumber = data['mobileNumber']?.toString() ?? '';
      if (mobileNumber.isEmpty) continue;

      final paidAmt = double.tryParse(data['paidAmount']?.toString() ?? '') ?? 0.0;
      var pendingAmt = double.tryParse(data['pendingAmount']?.toString() ?? '') ?? 0.0;
      // In INR, amounts less than 1.0 are considered fully settled/paid (eliminate floating-point drift)
      if (pendingAmt < 1.0) {
        pendingAmt = 0.0;
      }
      final rawTotal = double.tryParse(data['totalAmount']?.toString() ?? '') ?? 0.0;
      final totalAmt = (paidAmt + pendingAmt > 0) ? (paidAmt + pendingAmt) : rawTotal;

      if (usersMap.containsKey(mobileNumber)) {
        usersMap[mobileNumber]!['paidAmount'] = (usersMap[mobileNumber]!['paidAmount'] as double) + paidAmt;
        usersMap[mobileNumber]!['pendingAmount'] = (usersMap[mobileNumber]!['pendingAmount'] as double) + pendingAmt;
        usersMap[mobileNumber]!['totalAmount'] = (usersMap[mobileNumber]!['totalAmount'] as double) + totalAmt;
      } else {
        usersMap[mobileNumber] = {
          ...data,
          'paidAmount': paidAmt,
          'pendingAmount': pendingAmt,
          'totalAmount': totalAmt,
        };
      }
    }

    // Clean up floating point precision on aggregated totals
    for (final user in usersMap.values) {
      final pending = (user['pendingAmount'] as double? ?? 0.0);
      if (pending < 1.0) {
        user['pendingAmount'] = 0.0;
      }
    }

    return usersMap.values.toList();
  }

  Future<bool> updatePayment({
    required String id,
    required double pendingAmount,
    required double paidAmount,
    String? customerName,
    String? mobileNumber,
    String? machineId,
    String? reminderId,
  }) async {
    try {
      final double cleanPending = pendingAmount < 1.0 ? 0.0 : pendingAmount;
      final Map<String, dynamic> data = {
        '_id': id,
        'pendingAmount': cleanPending,
        'paidAmount': paidAmount,
      };
      if (customerName != null) data['customerName'] = customerName;
      if (mobileNumber != null) data['mobileNumber'] = mobileNumber;
      if (machineId != null) data['machineId'] = machineId;
      if (reminderId != null) data['reminderId'] = reminderId;

      await apiClient.dio.put('/update-payment', data: data);
      await loadPayments(); // Refresh list after update
      // Immediately refresh Home dashboard metrics in background
      ref.read(homeProvider.notifier).loadDashboardData(isSilent: true);
      return true;
    } catch (e) {
      debugPrint('❌ [PAYMENT_TRACKING] Update error: $e');
      return false;
    }
  }
}

final paymentTrackingProvider = StateNotifierProvider<PaymentTrackingNotifier, PaymentTrackingState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PaymentTrackingNotifier(apiClient, ref);
});
