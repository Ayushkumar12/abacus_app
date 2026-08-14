import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/announcement.dart';
import '../models/gallery_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  
  List<AnnouncementModel> _announcements = [];
  List<GalleryItemModel> _galleryItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    try {
      final results = await Future.wait([
        _apiService.getAnnouncements(),
        _apiService.getGallery(),
      ]);
      
      setState(() {
        _announcements = results[0] as List<AnnouncementModel>;
        _galleryItems = results[1] as List<GalleryItemModel>;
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
    final auth = Provider.of<AuthProvider>(context);
    final userName = auth.currentUser?.fullName ?? 'Arjun';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchHomeData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Top Custom Wave Header with Profile and Child Image Overlap
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Blue Header Wave
                        ClipPath(
                          clipper: HomeHeaderWaveClipper(),
                          child: Container(
                            width: double.infinity,
                            height: 220,
                            color: const Color(0xFF007AFF),
                            padding: const EdgeInsets.only(top: 55, left: 20, right: 20),
                            child: Stack(
                              children: [
                                // Background floating doodles
                                Positioned(
                                  left: 10,
                                  top: 10,
                                  child: CustomPaint(
                                    painter: HeaderBlocksPainter(),
                                    size: const Size(40, 40),
                                  ),
                                ),
                                Positioned(
                                  right: 40,
                                  top: 0,
                                  child: CustomPaint(
                                    painter: HeaderTrophyPainter(),
                                    size: const Size(35, 40),
                                  ),
                                ),
                                
                                // Profile Row Info
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Circular Avatar with Silhouette Icon
                                    const CircleAvatar(
                                      backgroundColor: Colors.white,
                                      radius: 24,
                                      child: Icon(
                                        Icons.person,
                                        color: Color(0xFF007AFF),
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Hello, $userName 👋',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Let\'s continue your learning journey',
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.85),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Notification Icon Container
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.notifications_none, color: Colors.white, size: 24),
                                        onPressed: () {
                                          // Notification clicked
                                        },
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Character Image Overlapping the Wave bottom right
                        Positioned(
                          right: 15,
                          width: 120,
                          height: 120,
                          child: Image.asset(
                            'assets/images/19.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // 2. Custom Promotion Banner Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0052B4), Color(0xFF007AFF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF007AFF).withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Sharpen Skills.\nBuild Confidence.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Abacus, Vedic Maths, Chess\nand more for a brighter future.',
                                    style: TextStyle(
                                      color: Color(0xFFFFCC00),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFCC00),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () {
                                      // Action Explore
                                    },
                                    child: const Text(
                                      'Explore Courses',
                                      style: TextStyle(
                                        color: Color(0xFF1E293B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // mini wooden abacus image right aligned
                            Image.asset(
                              'assets/images/20.png',
                              width: 90,
                              height: 90,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 3. Categories Cards horizontal list (exact mockup look)
                    SizedBox(
                      height: 125,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        children: [
                          _buildCategoryCard(
                            context,
                            'Abacus',
                            Image.asset('assets/images/abacus.png', width: 35, height: 35, fit: BoxFit.contain),
                            const Color(0xFFFFEECC),
                          ),
                          _buildCategoryCard(
                            context,
                            'Vedic Maths',
                            Image.asset('assets/images/22.png', width: 35, height: 35, fit: BoxFit.contain),
                            const Color(0xFFE8F5E9),
                          ),
                          _buildCategoryCard(
                            context,
                            'Chess',
                            Image.asset('assets/images/30.png', width: 35, height: 35, fit: BoxFit.contain),
                            const Color(0xFFFFFDE7),
                          ),
                          _buildCategoryCard(
                            context,
                            'Rubik\'s Cube',
                            Image.asset('assets/images/32.png', width: 35, height: 35, fit: BoxFit.contain),
                            const Color(0xFFF3E5F5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Latest Announcements horizontal list
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        'Latest Announcements',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _announcements.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text('No announcements at the moment.', style: TextStyle(fontSize: 13, color: Colors.grey)),
                          )
                        : SizedBox(
                            height: 110,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              itemCount: _announcements.length,
                              itemBuilder: (context, index) {
                                final item = _announcements[index];
                                return _buildHorizontalAnnouncementCard(item);
                              },
                            ),
                          ),
                    const SizedBox(height: 24),

                    // 5. Gallery clean horizontal rounded photos
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        'Gallery',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _galleryItems.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Text('No photos yet.', style: TextStyle(fontSize: 13, color: Colors.grey)),
                          )
                        : SizedBox(
                            height: 100,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              itemCount: _galleryItems.length,
                              itemBuilder: (context, index) {
                                final photo = _galleryItems[index];
                                return _buildCleanGalleryTile(photo);
                              },
                            ),
                          ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  // Categories Card Builder
  Widget _buildCategoryCard(BuildContext context, String name, Widget iconWidget, Color cardColor) {
    return Container(
      width: 95,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Action
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon/Illustration Container (colored background circle)
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: cardColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: iconWidget,
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Horizontal Announcement Card
  Widget _buildHorizontalAnnouncementCard(AnnouncementModel item) {
    final dateParts = item.dateStr.split(' ');
    final day = dateParts.isNotEmpty ? dateParts[0] : '30';
    final monthYear = dateParts.length > 1 ? dateParts.sublist(1).join(' ') : 'May 2026';

    return Container(
      width: 240,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Red/Pink Calendar Badge
          Container(
            width: 50,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFFD6D6)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  monthYear.split(' ').first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Announcement details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Clean Gallery Tile without Text Overlays
  Widget _buildCleanGalleryTile(GalleryItemModel photo) {
    return Container(
      width: 140,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          photo.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

// Wave clipper for Home Screen header
class HomeHeaderWaveClipper extends CustomClipper<Path> {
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

// Mini Background Doodle Painters for header Stack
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

class HeaderTrophyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.25, h * 0.2)
      ..lineTo(w * 0.75, h * 0.2)
      ..cubicTo(w * 0.75, h * 0.55, w * 0.65, h * 0.65, w * 0.5, h * 0.65)
      ..cubicTo(w * 0.35, h * 0.65, w * 0.25, h * 0.55, w * 0.25, h * 0.2)
      ..moveTo(w * 0.5, h * 0.65)
      ..lineTo(w * 0.5, h * 0.8)
      ..moveTo(w * 0.35, h * 0.8)
      ..lineTo(w * 0.65, h * 0.8)
      ..quadraticBezierTo(w * 0.65, h * 0.9, w * 0.7, h * 0.9)
      ..lineTo(w * 0.3, h * 0.9)
      ..quadraticBezierTo(w * 0.35, h * 0.9, w * 0.35, h * 0.8);
    canvas.drawPath(path, paint);

    final leftHandle = Path()
      ..moveTo(w * 0.25, h * 0.28)
      ..cubicTo(w * 0.1, h * 0.28, w * 0.1, h * 0.48, w * 0.25, h * 0.48);
    canvas.drawPath(leftHandle, paint);

    final rightHandle = Path()
      ..moveTo(w * 0.75, h * 0.28)
      ..cubicTo(w * 0.9, h * 0.28, w * 0.9, h * 0.48, w * 0.75, h * 0.48);
    canvas.drawPath(rightHandle, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Category custom illustration painters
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
          fontSize: 13,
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

    // Draw a stylized white queen and a black king piece
    final paintWhite = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;
    final paintWhiteOutline = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.5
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

    // Draw a isometric stylized Rubik's cube faces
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

      // outline
      final paintOutline = Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, paintOutline);
    }

    // Centered Rubik's cube points
    final c = Offset(w * 0.5, h * 0.52);
    final top = Offset(w * 0.5, h * 0.22);
    final left = Offset(w * 0.2, h * 0.38);
    final right = Offset(w * 0.8, h * 0.38);
    final botLeft = Offset(w * 0.2, h * 0.72);
    final botRight = Offset(w * 0.8, h * 0.72);
    final bottom = Offset(w * 0.5, h * 0.88);

    // Faces colors
    // Top Face (Red/Orange-ish)
    drawIsoFace([c, right, top, left], const Color(0xFFEF4444));
    // Left Face (Blue/Green-ish)
    drawIsoFace([c, left, botLeft, bottom], const Color(0xFF3B82F6));
    // Right Face (Yellow)
    drawIsoFace([c, bottom, botRight, right], const Color(0xFFF59E0B));

    // Inner stickers detail
    final paintGrid = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    
    // Grid line divisions
    canvas.drawLine(Offset(w * 0.35, h * 0.30), Offset(w * 0.65, h * 0.62), paintGrid);
    canvas.drawLine(Offset(w * 0.35, h * 0.46), Offset(w * 0.65, h * 0.78), paintGrid);
    canvas.drawLine(Offset(w * 0.65, h * 0.30), Offset(w * 0.35, h * 0.62), paintGrid);
    canvas.drawLine(Offset(w * 0.65, h * 0.46), Offset(w * 0.35, h * 0.78), paintGrid);
    canvas.drawLine(Offset(w * 0.5, h * 0.22), Offset(w * 0.5, h * 0.88), paintGrid);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
