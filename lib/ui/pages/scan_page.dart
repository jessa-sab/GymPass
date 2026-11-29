import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/scan_provider.dart';
import '../../theme/app_spacing.dart';
import '../atoms/app_loader.dart';
import '../molecules/message_view.dart';
import '../organisms/member_preview_card.dart';
import '../organisms/qr_scanner_view.dart';
import '../organisms/scan_result_card.dart';
import '../templates/page_template.dart';

/// Staff only: scan a member's QR code, preview the member, confirm check-in.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  @override
  void initState() {
    super.initState();
    // Always start at the camera when the tab opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScanProvider>().reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final staff = context.watch<AuthProvider>().user!;

    // Members never get this tab, but guard it anyway.
    if (!staff.isStaff) {
      return const PageTemplate(
        title: 'Scan',
        body: MessageView(
          icon: Icons.lock_outline,
          title: 'Staff only',
          message: 'Only gym staff can scan member QR codes.',
        ),
      );
    }

    final scan = context.watch<ScanProvider>();

    final Widget content = switch (scan.step) {
      ScanStep.scanning => Column(
          children: [
            QrScannerView(onDetect: scan.lookUp),
            const SizedBox(height: AppSpacing.lg),
            Text('Point the camera at the member\'s QR code',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ScanStep.lookingUp => const Padding(
          padding: EdgeInsets.only(top: 80),
          child: AppLoader(),
        ),
      ScanStep.preview || ScanStep.checkingIn => MemberPreviewCard(
          member: scan.member!,
          membership: scan.membership,
          lastCheckin: scan.lastCheckin,
          canCheckIn: scan.canCheckIn,
          isLoading: scan.step == ScanStep.checkingIn,
          onConfirm: () => scan.confirmCheckin(staff),
          onCancel: scan.reset,
        ),
      ScanStep.success => ScanResultCard(
          isSuccess: true,
          title: 'Checked in',
          message: '${scan.member!.fullName} · '
              '${DateFormatter.time(scan.checkedInAt!)}',
          onNext: scan.reset,
        ),
      ScanStep.error => ScanResultCard(
          isSuccess: false,
          title: 'Check-in failed',
          message: scan.error ?? 'Please try again.',
          onNext: scan.reset,
        ),
    };

    return PageTemplate(
      title: 'Scan Member',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [content],
      ),
    );
  }
}
