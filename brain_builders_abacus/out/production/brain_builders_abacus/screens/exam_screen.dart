import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/quiz.dart';
import 'quiz_screen.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final ApiService _apiService = ApiService();
  List<QuizModel> _quizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchQuizzes();
  }

  Future<void> _fetchQuizzes() async {
    try {
      final list = await _apiService.getQuizzes();
      setState(() {
        _quizzes = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  QuizModel? _findQuizForType(String type) {
    if (_quizzes.isEmpty) return null;
    if (type == 'abacus') {
      return _quizzes.firstWhere((q) => q.title.toLowerCase().contains('abacus'), orElse: () => _quizzes.first);
    } else {
      return _quizzes.firstWhere((q) => !q.title.toLowerCase().contains('abacus'), orElse: () => _quizzes.last);
    }
  }

  void _startExam(QuizModel? quiz, String examName) {
    if (quiz == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No quiz available for $examName at the moment.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QuizScreen(quiz: quiz)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchQuizzes,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // 1. Blue Wave Header
                    Stack(
                      children: [
                        ClipPath(
                          clipper: ExamHeaderWaveClipper(),
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            color: const Color(0xFF007AFF),
                            padding: const EdgeInsets.only(top: 55, left: 20, right: 20),
                            child: Stack(
                              children: [
                                // floating doodles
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
                                
                                // Header content
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Exam',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Explore our exam test and start your learning journey',
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.85),
                                            fontSize: 11,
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

                    // 2. White main sheet with 2x2 grid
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
                          const Center(
                            child: Text(
                              'Choose an exam',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 2x2 Grid of Exam Cards
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 0.74,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            children: [
                              _buildExamCard(
                                title: 'Abacus Level Test',
                                imageAsset: 'assets/images/41.png',
                                cardBg: const Color(0xFFFFF0F0),
                                btnColor: const Color(0xFFFF4D00),
                                onTap: () => _startExam(_findQuizForType('abacus'), 'Abacus Level Test'),
                              ),
                              _buildExamCard(
                                title: 'Speed Test',
                                imageAsset: 'assets/images/42.png',
                                cardBg: const Color(0xFFE8F5E9),
                                btnColor: const Color(0xFF4CD964),
                                onTap: () => _startExam(_findQuizForType('speed'), 'Speed Test'),
                              ),
                              _buildExamCard(
                                title: 'Mock Test',
                                imageAsset: 'assets/images/43.png',
                                cardBg: const Color(0xFFF3E5F5),
                                btnColor: const Color(0xFF8E24AA),
                                onTap: () => _startExam(_findQuizForType('mock'), 'Mock Test'),
                              ),
                              _buildExamCard(
                                title: 'Championship Test',
                                imageAsset: 'assets/images/44.png',
                                cardBg: const Color(0xFFFFFDE7),
                                btnColor: const Color(0xFFFFCC00),
                                onTap: () => _startExam(_findQuizForType('championship'), 'Championship Test'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildExamCard({
    required String title,
    required String imageAsset,
    required Color cardBg,
    required Color btnColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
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
        children: [
          // Illustration Image
          Expanded(
            child: Center(
              child: Image.asset(
                imageAsset,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.assignment_outlined,
                  size: 50,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Button
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: btnColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
                padding: EdgeInsets.zero,
              ),
              onPressed: onTap,
              child: Text(
                'Start Exam',
                style: TextStyle(
                  color: btnColor == const Color(0xFFFFCC00) ? Colors.black87 : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExamHeaderWaveClipper extends CustomClipper<Path> {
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
