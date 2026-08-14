import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/quiz.dart';
import 'quiz_screen.dart';

class PracticeScreen extends StatefulWidget {
  final bool initialFilter; // true for Exam tab, false for normal Practice

  const PracticeScreen({super.key, this.initialFilter = false});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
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

  @override
  Widget build(BuildContext context) {
    // Filter quizzes: timed exams vs regular practice
    final displayQuizzes = widget.initialFilter
        ? _quizzes.where((q) => q.title.toLowerCase().contains('exam') || q.id % 2 == 0).toList()
        : _quizzes.where((q) => !q.title.toLowerCase().contains('exam')).toList();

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
                    // 1. Blue Wave Header (Matches other tabs)
                    Stack(
                      children: [
                        ClipPath(
                          clipper: PracticeHeaderWaveClipper(),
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
                                
                                // Header Text and Notification
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          widget.initialFilter ? 'Practice Exams' : 'Practice',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.initialFilter
                                              ? 'Take timed assessments to unlock achievements'
                                              : 'Practice daily and improve your skills.',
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

                    // 2. White Container holding the main lists
                    Container(
                      transform: Matrix4.translationValues(0, -30, 0),
                      padding: const EdgeInsets.only(top: 24, bottom: 20),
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
                          // Heading: Quizs (matching exact misspelling in mockup Screen 3)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text(
                              widget.initialFilter ? 'Available Exams' : 'Quizs',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF007AFF),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Horizontal scroll of practice quizzes (Screen 3)
                          displayQuizzes.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
                                  child: Text('No quizzes available at the moment.', style: TextStyle(fontSize: 13, color: Colors.grey)),
                                )
                              : SizedBox(
                                  height: 205,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    itemCount: displayQuizzes.length,
                                    itemBuilder: (context, index) {
                                      final quiz = displayQuizzes[index];
                                      return _buildHorizontalQuizCard(quiz);
                                    },
                                  ),
                                ),
                          const SizedBox(height: 28),

                          // Heading: Unfinished Quiz (Practice only)
                          if (!widget.initialFilter) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Text(
                                'Unfinished Quiz',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF007AFF),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // List of unfinished items (vertical)
                            _buildUnfinishedQuizTile(
                              context,
                              _quizzes.isNotEmpty ? _quizzes.first : null,
                              'Abacus Quiz',
                              '20 Questions',
                              0.40,
                              const Color(0xFF5856D6), // Purple indicator
                            ),
                            _buildUnfinishedQuizTile(
                              context,
                              _quizzes.length > 1 ? _quizzes[1] : null,
                              'Vedic Math Quiz',
                              '20 Questions',
                              0.40,
                              const Color(0xFF007AFF), // Blue indicator
                            ),
                          ] else ...[
                            // Under Exams tab, show previous results / timed info
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Text(
                                'Exam Certifications',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF007AFF),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildCertificationTile(
                              'Level 1 Abacus Certification',
                              'Grade: A+',
                              1.0,
                              const Color(0xFF4CD964),
                            ),
                            _buildCertificationTile(
                              'Vedic Maths Speed Test',
                              'Grade: A',
                              1.0,
                              const Color(0xFFFF9500),
                            ),
                          ],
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

  // 1. Horizontal Quiz Card Builder matching Screen 3 of mockup
  Widget _buildHorizontalQuizCard(QuizModel quiz) {
    final isAbacus = quiz.courseName.toLowerCase().contains('abacus') ||
                     quiz.title.toLowerCase().contains('abacus');
    final progressColor = isAbacus ? const Color(0xFF5856D6) : const Color(0xFF4CD964);

    return Container(
      width: 155,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Study child image centered container
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  isAbacus ? 'assets/images/36.png' : 'assets/images/37.png',
                  height: 75,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Title
          Text(
            quiz.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),

          // Subtitle
          Text(
            '${quiz.numQuestions} Questions',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),

          // Action Row with Progress line and navigate icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Progress horizontal line
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: 0.45,
                    color: progressColor,
                    backgroundColor: progressColor.withValues(alpha: 0.15),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(quiz: quiz),
                    ),
                  );
                },
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF007AFF),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Vertical Unfinished Quiz Tile with Circular progress indicator
  Widget _buildUnfinishedQuizTile(
    BuildContext context,
    QuizModel? quiz,
    String backupTitle,
    String backupQuestions,
    double progress,
    Color ringColor,
  ) {
    final title = quiz?.title ?? backupTitle;
    final questions = quiz != null ? '${quiz.numQuestions} Questions' : backupQuestions;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Small studying thumbnail container
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6FC),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    title.toLowerCase().contains('abacus') ? 'assets/images/36.png' : 'assets/images/37.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              
              // Title and questions
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    questions,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Circular progress ring (40% in mockup)
          GestureDetector(
            onTap: () {
              if (quiz != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => QuizScreen(quiz: quiz)),
                );
              }
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: progress,
                    backgroundColor: ringColor.withValues(alpha: 0.15),
                    color: ringColor,
                    strokeWidth: 4,
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 3. Exam Certification Tile (Timed progress)
  Widget _buildCertificationTile(String title, String grade, double progress, Color ringColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: ringColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.emoji_events, color: ringColor, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    grade,
                    style: TextStyle(
                      fontSize: 10,
                      color: ringColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Icon(Icons.check_circle, color: Color(0xFF4CD964), size: 22),
        ],
      ),
    );
  }
}

// Wave clipper for Practice Screen header
class PracticeHeaderWaveClipper extends CustomClipper<Path> {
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
