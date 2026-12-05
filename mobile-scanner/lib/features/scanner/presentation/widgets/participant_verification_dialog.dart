import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../attendance/data/attendance_repository.dart';

class ParticipantVerificationDialog extends StatefulWidget {
  final AttendanceScanResult result;
  final VoidCallback onAllow;
  final VoidCallback onReject;

  const ParticipantVerificationDialog({
    super.key,
    required this.result,
    required this.onAllow,
    required this.onReject,
  });

  static Future<bool?> show(
    BuildContext context, {
    required AttendanceScanResult result,
    VoidCallback? onAllow,
    VoidCallback? onReject,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside; must choose Allow or Reject
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => ParticipantVerificationDialog(
        result: result,
        onAllow: () {
          Navigator.of(ctx).pop(true);
          if (onAllow != null) onAllow();
        },
        onReject: () {
          Navigator.of(ctx).pop(false);
          if (onReject != null) onReject();
        },
      ),
    );
  }

  @override
  State<ParticipantVerificationDialog> createState() => _ParticipantVerificationDialogState();
}

class _ParticipantVerificationDialogState extends State<ParticipantVerificationDialog> {
  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final isReadyToConfirm = result.status == AttendanceScanStatus.readyToConfirm;
    final isSuccess = result.status == AttendanceScanStatus.marked || isReadyToConfirm;
    final isDuplicate = result.status == AttendanceScanStatus.alreadyPresent;

    final Color primaryColor = isSuccess
        ? AppTheme.statusSuccessFg
        : isDuplicate
            ? AppTheme.statusErrorFg
            : AppTheme.statusAlreadyPresentFg;

    final Color bgColor = isSuccess
        ? const Color(0xFF0D2818)
        : isDuplicate
            ? const Color(0xFF2C0B0E)
            : const Color(0xFF2D2305);

    final String firstScanStr = result.firstScannedTime != null
        ? DateFormat('hh:mm:ss a').format(result.firstScannedTime!)
        : 'Earlier';

    return Dialog(
      backgroundColor: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: primaryColor, width: 2),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Icon Header
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: 0.2),
                  border: Border.all(color: primaryColor, width: 2),
                ),
                child: Icon(
                  isSuccess
                      ? Icons.verified_user
                      : isDuplicate
                          ? Icons.block
                          : Icons.warning_amber_rounded,
                  color: primaryColor,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Status Title
            Text(
              isReadyToConfirm
                  ? 'VERIFY PARTICIPANT'
                  : isSuccess
                      ? 'VERIFIED & APPROVED'
                      : isDuplicate
                          ? 'ALREADY MARKED PRESENT'
                          : 'VERIFICATION FAILED',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: primaryColor,
              ),
            ),

            Text(
              result.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),

            // Participant Details Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    Icons.badge,
                    'REGISTRATION ID',
                    result.registrationId.isNotEmpty ? result.registrationId : 'UNKNOWN',
                  ),
                  const Divider(color: Colors.white12, height: 16),
                  _buildDetailRow(
                    Icons.person,
                    'STUDENT NAME',
                    result.participantName ?? 'Participant Name',
                  ),
                  if (result.college != null && result.college!.isNotEmpty) ...[
                    const Divider(color: Colors.white12, height: 16),
                    _buildDetailRow(
                      Icons.account_balance,
                      'COLLEGE / INSTITUTION',
                      result.college!,
                    ),
                  ],
                  if (result.course != null && result.course!.isNotEmpty) ...[
                    const Divider(color: Colors.white12, height: 16),
                    _buildDetailRow(
                      Icons.school,
                      'COURSE & SEMESTER',
                      '${result.course} ${result.semester != null ? "- Sem ${result.semester}" : ""}',
                    ),
                  ],
                ],
              ),
            ),

            // Duplicate Scan Info Box
            if (isDuplicate) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.statusErrorBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.statusErrorFg),
                ),
                child: Column(
                  children: [
                    Text(
                      'Initial Scan: $firstScanStr',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '🚨 Check physical student ID card to ensure this is not an unauthorized duplicate pass.',
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],

            // Physical ID Card Check Reminder Banner
            if (isReadyToConfirm || isSuccess) ...[
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.badge_outlined, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Check physical Student ID card to confirm identity!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action Buttons: If ready to confirm -> show ALLOW & REJECT
            if (isReadyToConfirm) ...[
              Row(
                children: [
                  // Reject Button
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onReject,
                      icon: const Icon(Icons.close, color: AppTheme.statusErrorFg, size: 18),
                      label: const Text(
                        'REJECT',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.statusErrorFg,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.statusErrorFg, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Allow Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: widget.onAllow,
                      icon: const Icon(Icons.check, color: Colors.black, size: 18),
                      label: const Text(
                        'ALLOW',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusSuccessFg,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // For Already Present or Invalid QR -> Dismiss Button
              ElevatedButton(
                onPressed: widget.onReject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'CLOSE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
