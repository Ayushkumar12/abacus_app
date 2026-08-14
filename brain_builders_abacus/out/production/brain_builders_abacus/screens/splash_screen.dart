import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_container.dart';
import 'admin/admin_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Timer(const Duration(seconds: 3), () {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isAuthenticated) {
        if (auth.isAdmin) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeContainer()),
          );
        }
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF007AFF), // Premium solid blue background
        child: Stack(
          children: [
            // Background Doodles (PNG Assets + Custom Paint)
            // 1. Pencil Outline (Top Left)
            Positioned(
              left: 24,
              top: 80,
              child: CustomPaint(
                painter: PencilPainter(),
                size: const Size(55, 55),
              ),
            ),
            // 2. Rubik's Cube Outline (Top Right)
            Positioned(
              right: 24,
              top: 90,
              width: 70,
              height: 70,
              child: Image.asset(
                'assets/images/rubiks_cube.png',
                color: Colors.white.withValues(alpha: 0.18),
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            // 3. Trophy Outline (Middle Left - Upper)
            Positioned(
              left: 20,
              top: screenHeight * 0.28,
              width: 65,
              height: 65,
              child: Image.asset(
                'assets/images/trophy.png',
                color: Colors.white.withValues(alpha: 0.18),
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            // 4. Waving School Girl Outline (Middle Left - Lower)
            Positioned(
              left: 20,
              top: screenHeight * 0.40,
              width: 80,
              height: 80,
              child: Image.asset(
                'assets/images/school_girl.png',
                color: Colors.white.withValues(alpha: 0.18),
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            // 5. Plus Sign (Bottom Left)
            Positioned(
              left: 24,
              top: screenHeight * 0.60,
              child: CustomPaint(
                painter: PlusSignPainter(),
                size: const Size(45, 45),
              ),
            ),
            // 6. Math formula 1+2=3 (Middle Right - Upper)
            Positioned(
              right: 20,
              top: screenHeight * 0.30,
              child: CustomPaint(
                painter: MathDoodlePainter(),
                size: const Size(90, 45),
              ),
            ),
            // 7. ABC Blocks (Middle Right - Lower)
            Positioned(
              right: 20,
              top: screenHeight * 0.45,
              child: CustomPaint(
                painter: BlocksPainter(),
                size: const Size(55, 55),
              ),
            ),
            // 8. Graduation Cap Outline (Middle Right - Bottom)
            Positioned(
              right: 30,
              top: screenHeight * 0.54,
              width: 70,
              height: 70,
              child: Image.asset(
                'assets/images/graduation_cap.png',
                color: Colors.white.withValues(alpha: 0.18),
                colorBlendMode: BlendMode.srcIn,
              ),
            ),

            // White curved hill background at the bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 180,
              child: CustomPaint(
                painter: SplashBottomCurvePainter(),
              ),
            ),

            // Abacus Image placed on the hill
            Positioned(
              bottom: 15,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  'assets/images/abacus.png',
                  width: 260,
                  height: 220,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Foreground Text Content
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  // Logo Row matching Login and Signup screens
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFFCC00),
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RichText(
                            text: const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Brain ',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Georgia',
                                  ),
                                ),
                                TextSpan(
                                  text: 'Builders',
                                  style: TextStyle(
                                    color: Color(0xFFFF4D00),
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Georgia',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 100,
                                height: 2,
                                color: Colors.black,
                              ),
                              const Text(
                                '—ABACUS',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  const Text(
                    'BRAIN BUILDERS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Text(
                    'ABACUS',
                    style: TextStyle(
                      color: Color(0xFFFFCC00),
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Enhancing Skills\nEmpowering Futures',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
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

// White bottom curve painter drawing a hill shape
class SplashBottomCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height - 40); // curve starts 40px up from the bottom-left
    path.quadraticBezierTo(
      size.width * 0.5, size.height - 150, // peaks at 150px up in the middle
      size.width, size.height - 40, // curves down to 40px up at bottom-right
    );
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Background doodle painters
class PencilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    final path = Path()
      ..moveTo(w * 0.15, h * 0.75)
      ..lineTo(w * 0.75, h * 0.15)
      ..lineTo(w * 0.85, h * 0.25)
      ..lineTo(w * 0.25, h * 0.85)
      ..close()
      // Pencil tip
      ..moveTo(w * 0.15, h * 0.75)
      ..lineTo(w * 0.05, h * 0.85)
      ..lineTo(w * 0.25, h * 0.85)
      // Tip graphite line
      ..moveTo(w * 0.10, h * 0.80)
      ..lineTo(w * 0.15, h * 0.85)
      // Eraser line
      ..moveTo(w * 0.70, h * 0.20)
      ..lineTo(w * 0.80, h * 0.30);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PlusSignPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MathDoodlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    // Draw "1"
    final path1 = Path()
      ..moveTo(0.08 * w, 0.35 * h)
      ..lineTo(0.12 * w, 0.25 * h)
      ..lineTo(0.12 * w, 0.75 * h)
      ..moveTo(0.08 * w, 0.75 * h)
      ..lineTo(0.16 * w, 0.75 * h);
    canvas.drawPath(path1, paint);

    // Draw "+"
    final pathPlus = Path()
      ..moveTo(0.22 * w, 0.5 * h)
      ..lineTo(0.32 * w, 0.5 * h)
      ..moveTo(0.27 * w, 0.4 * h)
      ..lineTo(0.27 * w, 0.6 * h);
    canvas.drawPath(pathPlus, paint);

    // Draw "2"
    final path2 = Path()
      ..moveTo(0.38 * w, 0.35 * h)
      ..cubicTo(0.38 * w, 0.22 * h, 0.48 * w, 0.22 * h, 0.48 * w, 0.4 * h)
      ..quadraticBezierTo(0.48 * w, 0.6 * h, 0.38 * w, 0.75 * h)
      ..lineTo(0.5 * w, 0.75 * h);
    canvas.drawPath(path2, paint);

    // Draw "="
    final pathEquals = Path()
      ..moveTo(0.54 * w, 0.45 * h)
      ..lineTo(0.64 * w, 0.45 * h)
      ..moveTo(0.54 * w, 0.55 * h)
      ..lineTo(0.64 * w, 0.55 * h);
    canvas.drawPath(pathEquals, paint);

    // Draw "3"
    final path3 = Path()
      ..moveTo(0.7 * w, 0.35 * h)
      ..cubicTo(0.78 * w, 0.25 * h, 0.82 * w, 0.42 * h, 0.76 * w, 0.5 * h)
      ..cubicTo(0.84 * w, 0.58 * h, 0.8 * w, 0.75 * h, 0.7 * w, 0.75 * h);
    canvas.drawPath(path3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BlocksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    // Block size
    final double side = w * 0.44;

    // Cube C (top)
    final double cx = w * 0.28;
    final double cy = h * 0.05;
    canvas.drawRect(Rect.fromLTWH(cx, cy, side, side), paint);
    _drawLetter(canvas, 'C', cx, cy, side);

    // Cube A (bottom left)
    final double ax = w * 0.02;
    final double ay = h * 0.5;
    canvas.drawRect(Rect.fromLTWH(ax, ay, side, side), paint);
    _drawLetter(canvas, 'A', ax, ay, side);

    // Cube B (bottom right)
    final double bx = w * 0.54;
    final double by = h * 0.5;
    canvas.drawRect(Rect.fromLTWH(bx, by, side, side), paint);
    _drawLetter(canvas, 'B', bx, by, side);
  }

  void _drawLetter(Canvas canvas, String letter, double x, double y, double side) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.18),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(x + side / 2 - textPainter.width / 2, y + side / 2 - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
