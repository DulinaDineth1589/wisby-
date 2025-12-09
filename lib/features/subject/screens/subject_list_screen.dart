import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import 'package:wisby_2/features/auth/modals/models.dart';
import 'package:wisby_2/features/auth/screens/login_screen.dart';

// Provider family for subjects by grade
final subjectsProvider = FutureProvider.family<List<Subject>, String>((
  ref,
  gradeId,
) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.fetchSubjects(gradeId);
});

class SubjectListScreen extends ConsumerWidget {
  final String gradeId;

  const SubjectListScreen({super.key, required this.gradeId});

  // Available background images
  final List<String> _backgroundImages = const [
    'assets/images/Download Nature forest landscape background for free.jpg',
    'assets/images/download.jpg',
  ];

  Future<void> _triggerHaptic() async {
    HapticFeedback.lightImpact();
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 50);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider(gradeId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          'Subjects',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Color(0xFF6B4CE6),
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF90EE90),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF90EE90).withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),
          onPressed: () {
            _triggerHaptic();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.info_outline,
                color: Color(0xFF6B4CE6),
                size: 20,
              ),
            ),
            onPressed: () {
              _triggerHaptic();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/Download Nature forest landscape background for free.jpg',
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) {
                // Fallback gradient background
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFE3F2FD), Color(0xFFF5F5F5)],
                    ),
                  ),
                );
              },
            ),
          ),
          // Overlay for better readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.7),
                    Colors.white.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          // Content
          subjectsAsync.when(
            data: (subjects) {
              if (subjects.isEmpty) {
                return _buildEmptyState();
              }
              return _buildSubjectList(context, subjects);
            },
            loading: () => _buildLoadingState(),
            error: (error, stack) => _buildErrorState(error, ref),
          ),
          // Bottom Navigation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomNav(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectList(BuildContext context, List<Subject> subjects) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        bottom: 100,
      ),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return _buildSubjectCard(context, subject, index)
            .animate()
            .fadeIn(duration: 400.ms, delay: (100 * index).ms)
            .slideY(
              begin: 0.3,
              end: 0,
              duration: 400.ms,
              delay: (100 * index).ms,
            );
      },
    );
  }

  Widget _buildSubjectCard(BuildContext context, Subject subject, int index) {
    // Select image based on index (cycling through available images)
    final imageIndex = index % _backgroundImages.length;
    final backgroundImage = _backgroundImages[imageIndex];

    // Get subject-specific styling
    final cardStyle = _getCardStyle(subject.name);

    return GestureDetector(
      onTap: () {
        _triggerHaptic();
        context.push('/lessons-past-papers/${subject.id}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        height: 200,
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
              Positioned.fill(
                child: Image.asset(
                  backgroundImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback gradient
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: cardStyle['gradient'] as List<Color>,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Gradient Overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                ),
              ),

              // "ENGLISH" style colorful text overlay at top
              Positioned(
                top: 20,
                left: 20,
                right: 60,
                child: _buildColorfulTitle(subject.name),
              ),

              // Decorative elements
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    cardStyle['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),

              // Bottom section with subject info
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardStyle['color'] as Color,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(25),
                      bottomRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              subject.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            if (subject.description != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                subject.description!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorfulTitle(String text) {
    // Create colorful letters like in the reference image
    final letters = text.toUpperCase().split('');
    final colors = [
      const Color(0xFFFF6B6B), // Red
      const Color(0xFF4ECDC4), // Cyan
      const Color(0xFFFFE66D), // Yellow
      const Color(0xFF95E1D3), // Light green
      const Color(0xFFF38181), // Pink
      const Color(0xFFAA96DA), // Purple
      const Color(0xFFFCACA3), // Peach
      const Color(0xFFB9FAC9), // Mint
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 1,
        children: letters.asMap().entries.map((entry) {
          final colorIndex = entry.key % colors.length;
          return Text(
            entry.value,
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: colors[colorIndex],
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  offset: const Offset(2, 2),
                  blurRadius: 4,
                ),
                Shadow(
                  color: Colors.white.withValues(alpha: 0.3),
                  offset: const Offset(-1, -1),
                  blurRadius: 2,
                ),
              ],
              letterSpacing: 1,
            ),
          );
        }).toList(),
      ),
    );
  }

  Map<String, dynamic> _getCardStyle(String subjectName) {
    final nameLower = subjectName.toLowerCase();

    if (nameLower.contains('math')) {
      return {
        'color': const Color(0xFF4A90E2),
        'gradient': [const Color(0xFF4A90E2), const Color(0xFF357ABD)],
        'icon': Icons.calculate_outlined,
      };
    } else if (nameLower.contains('science')) {
      return {
        'color': const Color(0xFF27AE60),
        'gradient': [const Color(0xFF27AE60), const Color(0xFF229954)],
        'icon': Icons.science_outlined,
      };
    } else if (nameLower.contains('english') ||
        nameLower.contains('language')) {
      return {
        'color': const Color(0xFFE74C3C),
        'gradient': [const Color(0xFFE74C3C), const Color(0xFFC0392B)],
        'icon': Icons.book_outlined,
      };
    } else if (nameLower.contains('history')) {
      return {
        'color': const Color(0xFF8E44AD),
        'gradient': [const Color(0xFF8E44AD), const Color(0xFF7D3C98)],
        'icon': Icons.history_edu_outlined,
      };
    } else if (nameLower.contains('art')) {
      return {
        'color': const Color(0xFFF39C12),
        'gradient': [const Color(0xFFF39C12), const Color(0xFFE67E22)],
        'icon': Icons.palette_outlined,
      };
    } else if (nameLower.contains('music')) {
      return {
        'color': const Color(0xFFE91E63),
        'gradient': [const Color(0xFFE91E63), const Color(0xFFC2185B)],
        'icon': Icons.music_note_outlined,
      };
    } else {
      return {
        'color': const Color(0xFF3498DB),
        'gradient': [const Color(0xFF3498DB), const Color(0xFF2980B9)],
        'icon': Icons.school_outlined,
      };
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.school_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No subjects available',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for updates',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B4CE6)),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading subjects...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                await _triggerHaptic();
                ref.invalidate(subjectsProvider(gradeId));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B4CE6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 5,
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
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
                _buildNavItem(context, Icons.home_rounded, 'Home', false),
                _buildNavItem(
                  context,
                  Icons.emoji_events_rounded,
                  'Leaderboard',
                  false,
                ),
                _buildNavItem(context, Icons.person_rounded, 'Profile', false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    bool isActive,
  ) {
    return GestureDetector(
      onTap: () async {
        await _triggerHaptic();
        if (label == 'Home') {
          context.go('/home');
        } else if (label == 'Leaderboard') {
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
}
