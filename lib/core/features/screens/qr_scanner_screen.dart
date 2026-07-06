import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as ms;
import 'dart:ui' as ui;
import 'package:ahmed/services/api_service.dart';
import 'package:ahmed/core/features/screens/attconfirmed.dart';

class QRScannerScreen extends StatefulWidget {
  final Map<String, dynamic>? lectureData;
  const QRScannerScreen({super.key, this.lectureData});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin {
  final ms.MobileScannerController controller = ms.MobileScannerController();
  final ApiService _apiService = ApiService();
  late AnimationController _animationController;
  late Animation<double> _animation;

  String? _scannedCode;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
  }

  void _onBarcodeDetected(ms.BarcodeCapture capture) {
    if (_scannedCode != null || _isSubmitting) return;
    final barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
        setState(() {
          _scannedCode = barcode.rawValue;
        });
        // اهتزاز/إشعار بسيط للمستخدم إن الكود اتقرا
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم قراءة الكود، اضغط Verify لتأكيد الحضور'), duration: Duration(seconds: 2)),
        );
        break;
      }
    }
  }

  Future<void> _submitAttendance() async {
    if (_scannedCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('امسح كود الـ QR الخاص بالمحاضرة أولاً')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final result = await _apiService.submitAttendance(
        qrToken: _scannedCode!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance Recorded Successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Return to MyProfile page as requested
        Navigator.popUntil(context, (route) => route.isFirst);
        Navigator.pushReplacementNamed(context, '/my_profile');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _scannedCode = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: ${e.toString().replaceAll('Exception: ', '')}')),
        );
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Precise colors from design palette
    const bgDark = Color(0xFF151521);
    const boxBg = Color(0xFF28283E);
    const textGrey = Color(0xFFB4B4CC);
    const gradientTop = Color(0xFFB4B4CC);
    const gradientBottom = Color(0xFF7D7D9F);

    return Scaffold(
      backgroundColor: bgDark,
      body: Stack(
        children: [
          // Camera Feed
          ms.MobileScanner(
            controller: controller,
            onDetect: _onBarcodeDetected,
          ),

          // High-fidelity Overlay
          const ScannerOverlay(),

          // Animated Scanning Line
          Align(
            alignment: const Alignment(0, -0.4),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.75,
              height: MediaQuery.of(context).size.width * 0.75,
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      final scanWindowSize =
                          MediaQuery.of(context).size.width * 0.75;
                      return Positioned(
                        top: scanWindowSize * _animation.value,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white,
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                            gradient: LinearGradient(
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.white,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // UI Elements
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Scan QR Code',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFF151521),
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Verify Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Container(
                    width: double.infinity,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [gradientTop, gradientBottom],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: gradientBottom,
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitAttendance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              _scannedCode != null ? 'Verify' : 'Scan a QR code',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Tip Box
                Padding(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    bottom: 24,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: boxBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF3D3D4D),
                          ),
                          child: const Icon(
                            Icons.lightbulb,
                            color: Color(0xFFFDC02A),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'Make sure the QR code is clearly visible on your device\'s screen.',
                            style: TextStyle(
                              color: textGrey,
                              fontSize: 14,
                              height: 1.4,
                            ),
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

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final scanWindowSize = MediaQuery.of(context).size.width * 0.75;

    return Stack(
      children: [
        // Cutout background
        CustomScannerColorFiltered(
          colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcOut),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Align(
                alignment: const Alignment(0, -0.4),
                child: Container(
                  width: scanWindowSize,
                  height: scanWindowSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Scan frame
        Align(
          alignment: const Alignment(0, -0.4),
          child: Container(
            width: scanWindowSize,
            height: scanWindowSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Stack(
              children: [
                // Corners
                Positioned(
                  top: 0,
                  left: 0,
                  child: _Corner(quarterTurns: 0),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: _Corner(quarterTurns: 1),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: _Corner(quarterTurns: 2),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: _Corner(quarterTurns: 3),
                ),

                // Center Guide
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 100,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Position QR code within frame',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Helper text below the frame
        Align(
          alignment: const Alignment(0, -0.4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: scanWindowSize + 96), // Offset from the center
              const Text(
                'Point your camera at the lecture QR code',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Corner extends StatelessWidget {
  final int quarterTurns;
  const _Corner({required this.quarterTurns});

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: quarterTurns,
      child: Container(
        padding: const EdgeInsets.all(12),
        child: CustomPaint(size: const Size(30, 30), painter: _CornerPainter()),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB4B4CC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final ui.Path path = ui.Path()
      ..moveTo(0, 20)
      ..lineTo(0, 0)
      ..lineTo(20, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CustomScannerColorFiltered extends StatelessWidget {
  final ColorFilter colorFilter;
  final Widget child;

  const CustomScannerColorFiltered({
    super.key,
    required this.colorFilter,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(colorFilter: colorFilter, child: child);
  }
}
