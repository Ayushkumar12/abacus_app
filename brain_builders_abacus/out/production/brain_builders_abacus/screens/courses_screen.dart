import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/course.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final ApiService _apiService = ApiService();
  List<CourseModel> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  Future<void> _fetchCourses() async {
    try {
      final list = await _apiService.getCourses();
      setState(() {
        _courses = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  CourseModel _findCourse(String name) {
    return _courses.firstWhere(
      (c) => c.name.toLowerCase().contains(name.toLowerCase()),
      orElse: () => CourseModel(
        id: 0,
        name: name,
        description: 'Learn $name techniques and master calculations.',
        iconName: name.toLowerCase().replaceAll(' ', '_'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchCourses,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // 1. Blue Wave Header
                    Stack(
                      children: [
                        ClipPath(
                          clipper: CoursesHeaderWaveClipper(),
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            color: const Color(0xFF007AFF),
                            padding: const EdgeInsets.only(top: 55, left: 20, right: 20),
                            child: Stack(
                              children: [
                                // Background doodles
                                Positioned(
                                  left: 20,
                                  top: 10,
                                  child: CustomPaint(
                                    painter: HeaderBlocksPainter(),
                                    size: const Size(45, 45),
                                  ),
                                ),
                                Positioned(
                                  right: 20,
                                  top: 15,
                                  child: CustomPaint(
                                    painter: HeaderMathPainter(),
                                    size: const Size(80, 40),
                                  ),
                                ),
                                
                                // Header Text Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Courses',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Explore our courses and start your learning journey',
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.85),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.notifications_none, color: Colors.white),
                                        onPressed: () {},
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // 2. Main White container holding grid
                    Container(
                      transform: Matrix4.translationValues(0, -30, 0),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Our Courses',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF007AFF), // Blue text
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 2x2 Grid of cards matching mockup Screen 2
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 0.76,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            children: [
                              _buildGridCard(
                                context,
                                _findCourse('Abacus'),
                                Image.asset('assets/images/abacus.png', height: 110, fit: BoxFit.contain),
                                const Color(0xFFE3F2FD),
                                const Color(0xFF007AFF),
                                const Color(0xFFBBDEFB),
                              ),
                              _buildGridCard(
                                context,
                                _findCourse('Vedic Maths'),
                                Image.asset('assets/images/22.png', height: 100, fit: BoxFit.contain),
                                const Color(0xFFE8F5E9),
                                const Color(0xFF43A047),
                                const Color(0xFFC8E6C9),
                              ),
                              _buildGridCard(
                                context,
                                _findCourse('Chess'),
                                Image.asset('assets/images/30.png', height: 100, fit: BoxFit.contain),
                                const Color(0xFFFFFDE7),
                                const Color(0xFFE65100),
                                const Color(0xFFFFF9C4),
                              ),
                              _buildGridCard(
                                context,
                                _findCourse('Rubik\'s Cube'),
                                Image.asset('assets/images/32.png', height: 100, fit: BoxFit.contain),
                                const Color(0xFFF3E5F5),
                                const Color(0xFF8E24AA),
                                const Color(0xFFE1BEE7),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),

                          // Graduation cap icon at the center footer
                          const Center(
                            child: Icon(
                              Icons.school_outlined,
                              color: Color(0xFF0F172A),
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // Helper Grid Card Builder
  Widget _buildGridCard(
    BuildContext context,
    CourseModel course,
    Widget illustration,
    Color bgColor,
    Color textColor,
    Color arrowBgColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Graphic Illustration Container (centered top)
          Expanded(
            child: Center(
              child: illustration,
            ),
          ),
          const SizedBox(height: 8),
          
          // Row with Text and Arrow Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  course.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: arrowBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_forward,
                  color: textColor,
                  size: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Wave clipper for Courses Screen header
class CoursesHeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.cubicTo(
      size.width * 0.35, size.height,
      size.width * 0.70, size.height - 70,
      size.width, size.height - 25,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Background doodle painters
class HeaderBlocksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    
    final w = size.width;
    final h = size.height;
    final side = w * 0.44;

    canvas.drawRect(Rect.fromLTWH(w * 0.28, h * 0.05, side, side), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.02, h * 0.5, side, side), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.54, h * 0.5, side, side), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HeaderMathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final double w = size.width;
    final double h = size.height;

    // Draw 1+2=3
    final path1 = Path()
      ..moveTo(0.08 * w, 0.35 * h)
      ..lineTo(0.12 * w, 0.25 * h)
      ..lineTo(0.12 * w, 0.75 * h);
    canvas.drawPath(path1, paint);

    final pathPlus = Path()
      ..moveTo(0.22 * w, 0.5 * h)
      ..lineTo(0.32 * w, 0.5 * h)
      ..moveTo(0.27 * w, 0.4 * h)
      ..lineTo(0.27 * w, 0.6 * h);
    canvas.drawPath(pathPlus, paint);

    final path2 = Path()
      ..moveTo(0.38 * w, 0.35 * h)
      ..cubicTo(0.38 * w, 0.22 * h, 0.48 * w, 0.22 * h, 0.48 * w, 0.4 * h)
      ..quadraticBezierTo(0.48 * w, 0.6 * h, 0.38 * w, 0.75 * h)
      ..lineTo(0.5 * w, 0.75 * h);
    canvas.drawPath(path2, paint);

    final pathEquals = Path()
      ..moveTo(0.54 * w, 0.45 * h)
      ..lineTo(0.64 * w, 0.45 * h)
      ..moveTo(0.54 * w, 0.55 * h)
      ..lineTo(0.64 * w, 0.55 * h);
    canvas.drawPath(pathEquals, paint);

    final path3 = Path()
      ..moveTo(0.7 * w, 0.35 * h)
      ..cubicTo(0.78 * w, 0.25 * h, 0.82 * w, 0.42 * h, 0.76 * w, 0.5 * h)
      ..cubicTo(0.84 * w, 0.58 * h, 0.8 * w, 0.75 * h, 0.7 * w, 0.75 * h);
    canvas.drawPath(path3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Course custom illustration painters
class MathSymbolsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final textPaint = TextPainter(
      textDirection: TextDirection.ltr,
    );

    void drawCircleSymbol(Color color, String symbol, Offset offset, double radius) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(offset, radius, paint);

      textPaint.text = TextSpan(
        text: symbol,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );
      textPaint.layout();
      textPaint.paint(
        canvas,
        Offset(offset.dx - textPaint.width / 2, offset.dy - textPaint.height / 2),
      );
    }

    final double w = size.width;
    final double h = size.height;

    // Green Circle (Plus) top-left
    drawCircleSymbol(const Color(0xFF4CD964), '+', Offset(w * 0.25, h * 0.25), w * 0.22);
    // Coral Circle (Multiply) middle-right
    drawCircleSymbol(const Color(0xFFFF9500), '×', Offset(w * 0.75, h * 0.38), w * 0.22);
    // Pink Circle (Divide) top-right
    drawCircleSymbol(const Color(0xFFFF2D55), '÷', Offset(w * 0.70, h * 0.15), w * 0.18);
    // Blue Circle (Minus) bottom-left/middle
    drawCircleSymbol(const Color(0xFF007AFF), '−', Offset(w * 0.42, h * 0.72), w * 0.24);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ChessPiecePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final paintWhite = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    final paintWhiteOutline = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final paintBlack = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.fill;

    // White piece (Left)
    final pathWhite = Path()
      ..moveTo(w * 0.2, h * 0.85)
      ..lineTo(w * 0.45, h * 0.85)
      ..lineTo(w * 0.4, h * 0.80)
      ..lineTo(w * 0.38, h * 0.50)
      ..quadraticBezierTo(w * 0.48, h * 0.35, w * 0.32, h * 0.25)
      ..quadraticBezierTo(w * 0.18, h * 0.35, w * 0.27, h * 0.50)
      ..lineTo(w * 0.25, h * 0.80)
      ..close();
    canvas.drawPath(pathWhite, paintWhite);
    canvas.drawPath(pathWhite, paintWhiteOutline);
    canvas.drawCircle(Offset(w * 0.325, h * 0.23), w * 0.05, paintWhite);
    canvas.drawCircle(Offset(w * 0.325, h * 0.23), w * 0.05, paintWhiteOutline);

    // Black piece (Right)
    final pathBlack = Path()
      ..moveTo(w * 0.55, h * 0.85)
      ..lineTo(w * 0.8, h * 0.85)
      ..lineTo(w * 0.75, h * 0.80)
      ..lineTo(w * 0.73, h * 0.45)
      ..quadraticBezierTo(w * 0.82, h * 0.30, w * 0.67, h * 0.22)
      ..quadraticBezierTo(w * 0.53, h * 0.30, w * 0.62, h * 0.45)
      ..lineTo(w * 0.60, h * 0.80)
      ..close();
    canvas.drawPath(pathBlack, paintBlack);
    canvas.drawCircle(Offset(w * 0.675, h * 0.20), w * 0.05, paintBlack);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RubiksCubePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    void drawIsoFace(List<Offset> points, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      final path = Path()
        ..moveTo(points[0].dx, points[0].dy)
        ..lineTo(points[1].dx, points[1].dy)
        ..lineTo(points[2].dx, points[2].dy)
        ..lineTo(points[3].dx, points[3].dy)
        ..close();
      canvas.drawPath(path, paint);

      final paintOutline = Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, paintOutline);
    }

    final c = Offset(w * 0.5, h * 0.52);
    final top = Offset(w * 0.5, h * 0.22);
    final left = Offset(w * 0.2, h * 0.38);
    final right = Offset(w * 0.8, h * 0.38);
    final botLeft = Offset(w * 0.2, h * 0.72);
    final botRight = Offset(w * 0.8, h * 0.72);
    final bottom = Offset(w * 0.5, h * 0.88);

    drawIsoFace([c, right, top, left], const Color(0xFFEF4444));
    drawIsoFace([c, left, botLeft, bottom], const Color(0xFF3B82F6));
    drawIsoFace([c, bottom, botRight, right], const Color(0xFFF59E0B));

    final paintGrid = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(Offset(w * 0.35, h * 0.30), Offset(w * 0.65, h * 0.62), paintGrid);
    canvas.drawLine(Offset(w * 0.35, h * 0.46), Offset(w * 0.65, h * 0.78), paintGrid);
    canvas.drawLine(Offset(w * 0.65, h * 0.30), Offset(w * 0.35, h * 0.62), paintGrid);
    canvas.drawLine(Offset(w * 0.65, h * 0.46), Offset(w * 0.35, h * 0.78), paintGrid);
    canvas.drawLine(Offset(w * 0.5, h * 0.22), Offset(w * 0.5, h * 0.88), paintGrid);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
