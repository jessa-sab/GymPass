import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Camera preview with a scanning frame. Reads QR codes only and passes the
/// text to [onDetect]; the page decides what to do with it.
class QrScannerView extends StatefulWidget {
  final ValueChanged<String> onDetect;

  const QrScannerView({super.key, required this.onDetect});

  @override
  State<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends State<QrScannerView> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  @override
  void dispose() {
    _controller.dispose(); // turns the camera off
    super.dispose();
  }

  void _handle(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onDetect(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.text),
            MobileScanner(
              controller: _controller,
              onDetect: _handle,
              errorBuilder: (context, error) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    'Camera unavailable. Allow camera access for GymPass '
                    'in your phone settings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
            // Scanning frame. IgnorePointer lets touches reach the camera.
            IgnorePointer(
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: 0.65,
                  heightFactor: 0.65,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 3),
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
