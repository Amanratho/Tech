import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'notification_bell.dart';
import '../../features/home/providers/home_provider.dart';
import '../../features/summary/providers/billing_history_provider.dart';
import '../../features/statement/providers/statement_provider.dart';
import '../../features/reminders/providers/reminders_provider.dart';
import '../../features/payments/providers/payment_tracking_provider.dart';
import '../../features/machine_maintenance/providers/machine_maintenance_provider.dart';
import '../../features/profile/providers/profile_provider.dart';

class RentVedaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final VoidCallback? onBackTap;
  
  const RentVedaAppBar({super.key, this.showBackButton = false, this.onBackTap});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56 + MediaQuery.of(context).padding.top,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: BoxDecoration(
        color: AppColors.bgSurface.withValues(alpha: 0.95),
        border: const Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo / Back Button
            Row(
              children: [
                if (showBackButton)
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: GestureDetector(
                      onTap: () {
                        if (onBackTap != null) {
                          onBackTap!();
                        } else if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          context.go('/home');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.bgMain,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.arrow_back, size: 20, color: AppColors.textMain),
                      ),
                    ),
                  ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'R',
                      style: AppTypography.screenHeader.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                RichText(
                  text: TextSpan(
                    style: AppTypography.screenHeader,
                    children: [
                      const TextSpan(text: 'Rent', style: TextStyle(color: AppColors.textMain)),
                      TextSpan(text: 'Veda', style: TextStyle(color: AppColors.primaryGold)),
                    ],
                  ),
                ),
              ],
            ),

            // Right side: Refresh icon + Notification bell
            Row(
              children: const [
                _GlobalRefreshButton(),
                SizedBox(width: 8),
                NotificationBell(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GlobalRefreshButton extends ConsumerStatefulWidget {
  const _GlobalRefreshButton();

  @override
  ConsumerState<_GlobalRefreshButton> createState() => _GlobalRefreshButtonState();
}

class _GlobalRefreshButtonState extends ConsumerState<_GlobalRefreshButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    _controller.repeat();

    try {
      final location = GoRouterState.of(context).uri.path;
      if (location.contains('bill-history')) {
        await ref.read(billingHistoryProvider.notifier).loadBills();
      } else if (location.contains('payment-tracking')) {
        await ref.read(paymentTrackingProvider.notifier).loadPayments();
      } else if (location.contains('statement')) {
        await ref.read(statementProvider.notifier).loadRentals();
      } else if (location.contains('reminders')) {
        await ref.read(remindersProvider.notifier).loadReminders();
      } else if (location.contains('machine-maintenance')) {
        await ref.read(machineMaintenanceProvider.notifier).fetchMachineSummary();
      } else if (location.contains('profile')) {
        await ref.read(profileProvider.notifier).fetchProfile();
      } else {
        // default / home
        await Future.wait([
          ref.read(homeProvider.notifier).loadDashboardData(),
          ref.read(remindersProvider.notifier).loadReminders(),
        ]);
      }
    } catch (_) {
      // Handled silently
    } finally {
      if (mounted) {
        _controller.stop();
        _controller.reset();
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleRefresh,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: RotationTransition(
          turns: _controller,
          child: const Icon(
            Icons.refresh_rounded,
            size: 24,
            color: AppColors.textMain,
          ),
        ),
      ),
    );
  }
}
