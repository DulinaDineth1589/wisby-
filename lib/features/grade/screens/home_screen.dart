import 'dart:math' show cos, sin;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import 'package:wisby_2/features/auth/modals/models.dart';
import 'package:wisby_2/features/auth/screens/login_screen.dart';

// Provider for grades list
final gradesProvider = FutureProvider<List<Grade>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.fetchGrades();
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Available background images
  final List<String> _backgroundImages = [
    'assets/images/download.jpg',
    'assets/images/Download Nature forest landscape background for free.jpg',
  ];

  Future<void> _triggerHaptic() async {
    HapticFeedback.lightImpact();
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 50);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradesAsync = ref.watch(gradesProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Animal Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF5F5DC), // Beige top
                  Color(0xFFEEEED1), // Light beige bottom
                ],
              ),
            ),
          ),

          // Bottom grass and animals
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(size.width, 250),
              painter: AnimalBackgroundPainter(),
            ),
          ),

          // Main Content
          SafeArea(
            child: Column(
              children: [
                // Header with title and action buttons
                _buildHeader(),

                // Grades List
                Expanded(
                  child: gradesAsync.when(
                    data: (grades) {
                      if (grades.isEmpty) {
                        return _buildEmptyState();
                      }
                      return _buildGradesList(grades);
                    },
                    loading: () => _buildLoadingState(),
                    error: (error, stack) => _buildErrorState(error),
                  ),
                ),

                // Bottom Navigation Bar
                _buildBottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Back/Menu button
          _buildGlassIconButton(
            icon: Icons.arrow_back_rounded,
            color: const Color.fromARGB(255, 50, 115, 205),
            onTap: () {
              _triggerHaptic();
              context.go('/login');
            },
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Grades',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5B4A8B),
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          _buildGlassIconButton(
            icon: Icons.volume_up_rounded,
            color: const Color.fromARGB(255, 50, 115, 205),
            onTap: () {
              _triggerHaptic();
              // Toggle sound
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGradesList(List<Grade> grades) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: grades.length,
      itemBuilder: (context, index) {
        final grade = grades[index];
        return _buildGradeCard(grade, index)
            .animate()
            .fadeIn(delay: (100 * index).ms, duration: 400.ms)
            .slideX(
              begin: 0.3,
              delay: (100 * index).ms,
              duration: 500.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }

  Widget _buildGradeCard(Grade grade, int index) {
    // Select image based on index (alternating between available images)
    final imageIndex = index % _backgroundImages.length;
    final backgroundImage = _backgroundImages[imageIndex];

    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        context.push('/subjects/${grade.id}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              // Background Image
              SizedBox(
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Image
                    Image.asset(
                      backgroundImage,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to gradient if image fails to load
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1a4d2e), Color(0xFF0d3d20)],
                            ),
                          ),
                        );
                      },
                    ),
                    // Gradient overlay for better text readability
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Content
              Column(
                children: [
                  // Top section with image (increased height for better visual)
                  const SizedBox(height: 160),

                  // Bottom section with grade info
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(25),
                        bottomRight: Radius.circular(25),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                grade.name,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2563EB),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                grade.description ??
                                    'Explore exciting subjects and learn new things!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', true),
                _buildNavItem(Icons.emoji_events_rounded, 'Leaderboard', false),
                _buildNavItem(Icons.person_rounded, 'Profile', false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        if (label == 'Leaderboard') {
          context.push('/leaderboard');
        } else if (label == 'Profile') {
          // Navigate to profile
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [Color(0xFF9ACD32), Color(0xFF7CB342)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isActive ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF9ACD32).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : const Color(0xFF5B4A8B),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isActive ? Colors.white : const Color(0xFF5B4A8B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child:
          Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const CircularProgressIndicator(
                      color: Color(0xFF5B4A8B),
                      strokeWidth: 4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '🎨 Loading grades...',
                    style: TextStyle(
                      color: Color(0xFF5B4A8B),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(
                duration: 1500.ms,
                color: Colors.white.withValues(alpha: 0.5),
              ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('😢', style: TextStyle(fontSize: 64)),
            SizedBox(height: 16),
            Text(
              'No grades available yet!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5B4A8B),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😕', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5B4A8B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _triggerHaptic();
                ref.invalidate(gradesProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9ACD32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                '🔄 Try Again!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ).animate().shake(duration: 600.ms),
    );
  }
}

// Custom Painter for Animal Background
class AnimalBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Green grass with hills
    final grassPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF90EE90), Color(0xFF7CCD7C)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw wavy grass hills
    final grassPath = Path();
    grassPath.moveTo(0, size.height * 0.3);

    // Create wavy hills
    for (double i = 0; i <= size.width; i += 50) {
      grassPath.quadraticBezierTo(
        i + 25,
        size.height * 0.25,
        i + 50,
        size.height * 0.3,
      );
    }

    grassPath.lineTo(size.width, size.height);
    grassPath.lineTo(0, size.height);
    grassPath.close();

    canvas.drawPath(grassPath, grassPaint);

    // Draw palm trees
    _drawPalmTree(canvas, size.width * 0.1, size.height * 0.5);
    _drawPalmTree(canvas, size.width * 0.85, size.height * 0.55);

    // Draw cute animals
    _drawZebra(canvas, size.width * 0.12, size.height * 0.65);
    _drawElephant(canvas, size.width * 0.28, size.height * 0.68);
    _drawTiger(canvas, size.width * 0.45, size.height * 0.66);
    _drawLion(canvas, size.width * 0.62, size.height * 0.67);
    _drawGiraffe(canvas, size.width * 0.78, size.height * 0.55);
  }

  void _drawPalmTree(Canvas canvas, double x, double y) {
    // Trunk
    final trunkPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.fill;

    final trunkPath = Path();
    trunkPath.moveTo(x - 8, y + 60);
    trunkPath.quadraticBezierTo(x - 10, y + 30, x - 5, y);
    trunkPath.lineTo(x + 5, y);
    trunkPath.quadraticBezierTo(x + 10, y + 30, x + 8, y + 60);
    trunkPath.close();

    canvas.drawPath(trunkPath, trunkPaint);

    // Palm leaves
    final leafPaint = Paint()
      ..color = const Color(0xFF228B22)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * 3.14159 / 180;
      final leafPath = Path();
      leafPath.moveTo(x, y - 5);
      leafPath.quadraticBezierTo(
        x + 30 * cos(angle),
        y - 20 + 30 * sin(angle),
        x + 35 * cos(angle),
        y - 10 + 35 * sin(angle),
      );
      leafPath.quadraticBezierTo(
        x + 25 * cos(angle),
        y - 5 + 25 * sin(angle),
        x,
        y - 5,
      );
      canvas.drawPath(leafPath, leafPaint);
    }
  }

  void _drawZebra(Canvas canvas, double x, double y) {
    // Body
    final bodyPaint = Paint()..color = Colors.white;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 35, height: 30),
      bodyPaint,
    );

    // Head
    canvas.drawCircle(Offset(x - 12, y - 10), 12, bodyPaint);

    // Stripes
    final stripePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(x - 10 + i * 8, y - 8),
        Offset(x - 10 + i * 8, y + 8),
        stripePaint,
      );
    }

    // Ear
    final earPaint = Paint()..color = const Color(0xFFFFB6C1);
    canvas.drawCircle(Offset(x - 16, y - 18), 4, earPaint);

    // Eye
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 10, y - 12), 2, eyePaint);
  }

  void _drawElephant(Canvas canvas, double x, double y) {
    // Body
    final bodyPaint = Paint()..color = const Color(0xFF87CEEB);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 40, height: 35),
      bodyPaint,
    );

    // Head
    canvas.drawCircle(Offset(x - 15, y - 8), 15, bodyPaint);

    // Trunk
    final trunkPath = Path();
    trunkPath.moveTo(x - 22, y - 3);
    trunkPath.quadraticBezierTo(x - 30, y + 5, x - 25, y + 15);
    canvas.drawPath(
      trunkPath,
      Paint()
        ..color = const Color(0xFF87CEEB)
        ..strokeWidth = 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Ear
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x - 20, y - 10), width: 12, height: 18),
      bodyPaint,
    );

    // Eye
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 12, y - 12), 2, eyePaint);
  }

  void _drawTiger(Canvas canvas, double x, double y) {
    // Body
    final bodyPaint = Paint()..color = const Color(0xFFFFA500);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 38, height: 32),
      bodyPaint,
    );

    // Head
    canvas.drawCircle(Offset(x - 13, y - 8), 13, bodyPaint);

    // Stripes
    final stripePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(x - 8 + i * 10, y - 5),
        Offset(x - 8 + i * 10, y + 5),
        stripePaint,
      );
    }

    // Ears
    final earPaint = Paint()..color = const Color(0xFFFFA500);
    canvas.drawCircle(Offset(x - 18, y - 18), 5, earPaint);
    canvas.drawCircle(Offset(x - 8, y - 18), 5, earPaint);

    // Face details
    final facePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(x - 13, y - 3), 8, facePaint);

    // Eyes
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 16, y - 10), 2, eyePaint);
    canvas.drawCircle(Offset(x - 10, y - 10), 2, eyePaint);

    // Nose
    final nosePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 13, y - 5), 2, nosePaint);
  }

  void _drawLion(Canvas canvas, double x, double y) {
    // Body
    final bodyPaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 38, height: 32),
      bodyPaint,
    );

    // Mane
    final manePaint = Paint()..color = const Color(0xFFCD853F);
    canvas.drawCircle(Offset(x - 13, y - 8), 18, manePaint);

    // Head
    canvas.drawCircle(Offset(x - 13, y - 8), 13, bodyPaint);

    // Ears
    canvas.drawCircle(Offset(x - 20, y - 18), 5, bodyPaint);
    canvas.drawCircle(Offset(x - 6, y - 18), 5, bodyPaint);

    // Face
    final facePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(x - 13, y - 3), 8, facePaint);

    // Eyes
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 16, y - 10), 2, eyePaint);
    canvas.drawCircle(Offset(x - 10, y - 10), 2, eyePaint);

    // Nose
    canvas.drawCircle(Offset(x - 13, y - 5), 2, eyePaint);
  }

  void _drawGiraffe(Canvas canvas, double x, double y) {
    // Body
    final bodyPaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 20), width: 35, height: 38),
      bodyPaint,
    );

    // Long neck
    final neckPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    final neckPath = Path();
    neckPath.moveTo(x - 5, y + 5);
    neckPath.lineTo(x - 8, y - 25);
    neckPath.lineTo(x + 2, y - 25);
    neckPath.lineTo(x + 5, y + 5);
    neckPath.close();

    canvas.drawPath(neckPath, neckPaint);

    // Head
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x - 3, y - 30), width: 12, height: 15),
      bodyPaint,
    );

    // Spots
    final spotPaint = Paint()..color = const Color(0xFF8B4513);
    canvas.drawCircle(Offset(x - 5, y + 15), 3, spotPaint);
    canvas.drawCircle(Offset(x + 5, y + 20), 3, spotPaint);
    canvas.drawCircle(Offset(x, y + 25), 3, spotPaint);
    canvas.drawCircle(Offset(x - 3, y - 15), 2, spotPaint);

    // Horns
    canvas.drawCircle(Offset(x - 6, y - 38), 2, spotPaint);
    canvas.drawCircle(Offset(x, y - 38), 2, spotPaint);

    // Eye
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(x - 5, y - 32), 1.5, eyePaint);
  }

  @override
  bool shouldRepaint(AnimalBackgroundPainter oldDelegate) => false;
}
