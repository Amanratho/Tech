import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class WorkCompletedSheet extends StatelessWidget {
  final Map<String, dynamic> session;
  final List<dynamic> machines;
  final VoidCallback? onDismiss;

  const WorkCompletedSheet({
    super.key,
    required this.session,
    required this.machines,
    this.onDismiss,
  });

  static void show(
    BuildContext context, {
    required Map<String, dynamic> session,
    required List<dynamic> machines,
    VoidCallback? onDismiss,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WorkCompletedSheet(
        session: session,
        machines: machines,
        onDismiss: onDismiss,
      ),
    );
  }

  static String getMatchingRentType(String? type) {
    final t = (type ?? '').toUpperCase();
    if (t == 'TIME') return 'Hour';
    if (t == 'AREA') return 'Acre';
    if (t == 'COUNT') return 'Quantity';
    if (t == 'DISTANCE') return 'Km';
    return 'Hour';
  }

  String _getWorkDisplayLabel(BuildContext context) {
    final type = (session['type'] ?? '').toString().toUpperCase();
    final value = session['value']?.toString() ?? '';
    final qty = session['qty']?.toString() ?? '';

    if (type == 'TIME') {
      return '⏱️ $value ($qty ${tr('trackerHr')})';
    } else if (type == 'AREA') {
      return '🌾 $value';
    } else if (type == 'COUNT') {
      return '🔢 $value';
    } else if (type == 'DISTANCE') {
      return '📍 $value';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final targetRentType = getMatchingRentType(session['type']?.toString());
    
    // Split into matching and other machines
    final matchingMachines = machines.where((m) {
      final rType = (m['RentType'] ?? '').toString().toLowerCase();
      return rType == targetRentType.toLowerCase();
    }).toList();

    final otherMachines = machines.where((m) {
      final rType = (m['RentType'] ?? '').toString().toLowerCase();
      return rType != targetRentType.toLowerCase();
    }).toList();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Success Header Icon & Title
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.successBorder),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.successDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('workLoggedTitle') == 'workLoggedTitle' ? 'काम दर्ज हो गया!' : tr('workLoggedTitle'),
                      style: AppTypography.sectionHeader.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _getWorkDisplayLabel(context),
                      style: AppTypography.bodySecondary.copyWith(
                        color: AppColors.primaryGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          // Prompt
          Row(
            children: [
              const Icon(Icons.touch_app_rounded, size: 16, color: AppColors.primaryGold),
              const SizedBox(width: 6),
              Text(
                tr('selectMachineToBill') == 'selectMachineToBill'
                    ? 'बिल/एंट्री बनाने के लिए मशीन चुनें:'
                    : tr('selectMachineToBill'),
                style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Matching machines list
          if (matchingMachines.isNotEmpty) ...[
            ...matchingMachines.map((machine) => _buildMachineCard(context, machine, isRecommended: true)),
          ] else if (machines.isEmpty) ...[
            // No machines in user account
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Text(
                    tr('noMachinesYet') == 'noMachinesYet' ? 'कोई मशीन नहीं मिली' : tr('noMachinesYet'),
                    style: AppTypography.bodySecondary,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/add-machine');
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(tr('addMachine')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textMain,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Has machines, but none match this rent type
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'आपकी कोई मशीन $targetRentType रेंट टाइप की नहीं है। किसी भी मशीन से एंट्री करें:',
                style: AppTypography.caption.copyWith(color: AppColors.textMuted),
              ),
            ),
            ...machines.take(3).map((machine) => _buildMachineCard(context, machine, isRecommended: false)),
          ],

          // Other machines (if matching machines exist and other machines also exist)
          if (matchingMachines.isNotEmpty && otherMachines.isNotEmpty) ...[
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(
                  'अन्य मशीनें (${otherMachines.length})',
                  style: AppTypography.caption.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w600),
                ),
                children: otherMachines.map((m) => _buildMachineCard(context, m, isRecommended: false)).toList(),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // "Do later" / Cancel button
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              onDismiss?.call();
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              tr('chooseLater') == 'chooseLater' ? 'बाद में एंट्री करें' : tr('chooseLater'),
              style: AppTypography.bodySecondary.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMachineCard(BuildContext context, dynamic machine, {required bool isRecommended}) {
    final name = (machine['Machine_name'] ?? 'Machine').toString();
    final rentType = (machine['RentType'] ?? 'Rate').toString();
    final image = machine['image'];
    final machineId = machine['_id'] ?? machine['Machine_id'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isRecommended ? AppColors.primaryGoldBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isRecommended ? AppColors.primary : AppColors.border,
          width: isRecommended ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        onTap: () {
          Navigator.pop(context);
          context.push('/start-entry', extra: {
            'machineId': machineId,
            'machineName': name,
            'rentType': rentType,
          });
        },
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 44,
            height: 44,
            color: AppColors.bgMain,
            child: image != null && image.toString().isNotEmpty
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.precision_manufacturing, color: AppColors.primaryGold),
                  )
                : const Icon(Icons.precision_manufacturing, color: AppColors.primaryGold),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: AppTypography.bodyMain.copyWith(fontWeight: FontWeight.bold, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isRecommended)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'MATCH',
                  style: AppTypography.badgeText.copyWith(
                    color: AppColors.textMain,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          'Rent Type: $rentType',
          style: AppTypography.caption.copyWith(color: AppColors.textMuted, fontSize: 11),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isRecommended ? AppColors.primary : AppColors.bgMain,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textMain),
        ),
      ),
    );
  }
}
