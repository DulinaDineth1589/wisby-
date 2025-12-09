import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import '../services/api_service.dart';

// Provider for API service
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// Provider for auth state
final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>(
  (ref) {
    return AuthNotifier(ref.read(apiServiceProvider));
  },
);

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final ApiService apiService;

  AuthNotifier(this.apiService) : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password, bool rememberMe) async {
    state = const AsyncValue.loading();
    try {
      final response = await apiService.signIn(email, password, rememberMe);
      final token = response['token'];

      if (token != null) {
        apiService.setToken(token);
        state = const AsyncValue.data(null);
      } else {
        throw Exception('No token received');
      }
    } catch (e, stack) {
      apiService.clearToken();
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> signUp(String name, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await apiService.signUp(name, email, password);
      final token = response['token'];

      if (token != null) {
        apiService.setToken(token);
        state = const AsyncValue.data(null);
      } else {
        throw Exception('No token received');
      }
    } catch (e, stack) {
      apiService.clearToken();
      state = AsyncValue.error(e, stack);
    }
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  final bool _rememberMe = true;
  bool _obscurePassword = true;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _triggerHaptic() async {
    HapticFeedback.lightImpact();
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 50);
    }
  }

  void _handleSubmit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    if (_isSignUp) {
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please enter your name')));
        return;
      }
      ref.read(authStateProvider.notifier).signUp(name, email, password);
    } else {
      ref.read(authStateProvider.notifier).signIn(email, password, _rememberMe);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final size = MediaQuery.of(context).size;

    ref.listen<AsyncValue<void>>(authStateProvider, (previous, next) {
      next.when(
        data: (_) => context.go('/home'),
        loading: () {},
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${_isSignUp ? "Sign up" : "Sign in"} failed: $error',
              ),
              backgroundColor: const Color(0xFFFF6B9D),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        },
      );
    });

    return Scaffold(
      body: Stack(
        children: [
          // Animated Nature Background
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return CustomPaint(
                painter: NatureBackgroundPainter(_animationController.value),
                size: Size(size.width, size.height),
              );
            },
          ),

          // Clouds decoration at top
          Positioned(
            top: 40,
            left: 20,
            child: _buildCloud(120, 60)
                .animate(onPlay: (controller) => controller.repeat())
                .moveX(
                  begin: 0,
                  end: 50,
                  duration: 8000.ms,
                  curve: Curves.easeInOut,
                ),
          ),
          Positioned(
            top: 80,
            right: -20,
            child: _buildCloud(160, 80)
                .animate(onPlay: (controller) => controller.repeat())
                .moveX(
                  begin: 0,
                  end: -30,
                  duration: 10000.ms,
                  curve: Curves.easeInOut,
                ),
          ),
          Positioned(top: 120, left: size.width * 0.5, child: _buildSun()),

          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 120),

                    // Glass Login Card
                    _buildLoginCard(authState),

                    const SizedBox(height: 24),

                    // Register/Login Toggle
                    _buildToggleButton(authState),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloud(double width, double height) {
    return CustomPaint(size: Size(width, height), painter: CloudPainter());
  }

  Widget _buildSun() {
    return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFFA726),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFA726).withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Sun rays
              for (int i = 0; i < 8; i++)
                Transform.rotate(
                  angle: (i * 3.14159 / 4),
                  child: Container(
                    width: 4,
                    height: 20,
                    margin: const EdgeInsets.only(bottom: 50),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFA726),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .rotate(duration: 10000.ms);
  }

  Widget _buildLoginCard(AsyncValue<void> authState) {
    return Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(37),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.5),
                      Colors.white.withValues(alpha: 0.3),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                          _isSignUp ? 'Create Account' : 'Welcome Back!',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF333333),
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(
                          begin: -0.3,
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                    const SizedBox(height: 8),
                    Text(
                      _isSignUp
                          ? 'Join the fun! 🎉'
                          : 'Let\'s learn together! 📚',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Name field (for signup)
                    if (_isSignUp) ...[
                      _buildGlassTextField(
                        controller: _nameController,
                        label: 'Username',
                        hint: 'Enter your username',
                        icon: Icons.person_rounded,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Email field
                    _buildGlassTextField(
                      controller: _emailController,
                      label: _isSignUp ? 'Email' : 'Username',
                      hint: _isSignUp
                          ? 'Enter your email'
                          : 'Enter your username',
                      icon: _isSignUp
                          ? Icons.email_rounded
                          : Icons.person_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Password field
                    _buildGlassTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Enter your password',
                      icon: Icons.lock_rounded,
                      isPassword: true,
                      obscureText: _obscurePassword,
                      onToggleVisibility: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      onSubmitted: (_) => _handleSubmit(),
                    ),

                    if (!_isSignUp) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: () {
                            _triggerHaptic();
                            // TODO: Implement forgot password
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF5B9FFF),
                          ),
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ] else
                      const SizedBox(height: 8),

                    const SizedBox(height: 16),

                    // Login/Signup Button (3D style)
                    _build3DButton(
                      text: _isSignUp ? 'Register' : 'Login',
                      isLoading: authState.isLoading,
                      onPressed: authState.isLoading
                          ? null
                          : () {
                              _triggerHaptic();
                              _handleSubmit();
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 200.ms, duration: 600.ms)
        .scale(delay: 200.ms, duration: 600.ms, curve: Curves.easeOutBack);
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Function(String)? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF555555),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.4),
                ),
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  onSubmitted: onSubmitted,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333),
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                    prefixIcon: Icon(
                      icon,
                      color: const Color(0xFF888888),
                      size: 22,
                    ),
                    suffixIcon: isPassword
                        ? IconButton(
                            icon: Icon(
                              obscureText
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: const Color(0xFF888888),
                              size: 22,
                            ),
                            onPressed: onToggleVisibility,
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _build3DButton({
    required String text,
    required bool isLoading,
    VoidCallback? onPressed,
  }) {
    return GestureDetector(
      onTapDown: onPressed != null ? (_) => setState(() {}) : null,
      onTapUp: onPressed != null
          ? (_) {
              setState(() {});
              onPressed();
            }
          : null,
      onTapCancel: () => setState(() {}),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5B9FFF), Color(0xFF3B7FDF)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B7FDF).withValues(alpha: 0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
            const BoxShadow(
              color: Colors.white,
              blurRadius: 3,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white.withValues(alpha: 0.3), Colors.transparent],
              stops: const [0.0, 0.5],
            ),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(AsyncValue<void> authState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(
                255,
                223,
                216,
                216,
              ).withValues(alpha: 0.3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Don't have an account?",
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: authState.isLoading
                      ? null
                      : () {
                          _triggerHaptic();
                          context.push('/signup');
                        },
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(
                      color: Color(0xFF5B9FFF),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Painter for Nature Background
class NatureBackgroundPainter extends CustomPainter {
  final double animationValue;

  NatureBackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    // Sky gradient
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF87CEEB),
        const Color(0xFFB0E0E6),
        const Color(0xFFE0F6FF),
      ],
    );

    final skyPaint = Paint()
      ..shader = skyGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      skyPaint,
    );

    // Hills in the background
    _drawHills(canvas, size);

    // Ground
    final groundGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF90EE90),
        const Color(0xFF7CCD7C),
        const Color(0xFF6FBF6F),
      ],
    );

    final groundPaint = Paint()
      ..shader = groundGradient.createShader(
        Rect.fromLTWH(0, size.height * 0.65, size.width, size.height * 0.35),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.65, size.width, size.height * 0.35),
      groundPaint,
    );

    // Add some grass texture
    _drawGrassTexture(canvas, size);

    // Trees
    _drawTrees(canvas, size);
  }

  void _drawHills(Canvas canvas, Size size) {
    // Far hill (light blue)
    final farHillPath = Path();
    farHillPath.moveTo(0, size.height * 0.5);
    farHillPath.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.35,
      size.width * 0.5,
      size.height * 0.45,
    );
    farHillPath.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.55,
      size.width,
      size.height * 0.48,
    );
    farHillPath.lineTo(size.width, size.height);
    farHillPath.lineTo(0, size.height);
    farHillPath.close();

    final farHillPaint = Paint()
      ..color = const Color(0xFFADD8E6)
      ..style = PaintingStyle.fill;

    canvas.drawPath(farHillPath, farHillPaint);

    // Middle hill (medium blue)
    final midHillPath = Path();
    midHillPath.moveTo(0, size.height * 0.58);
    midHillPath.quadraticBezierTo(
      size.width * 0.35,
      size.height * 0.48,
      size.width * 0.65,
      size.height * 0.55,
    );
    midHillPath.quadraticBezierTo(
      size.width * 0.85,
      size.height * 0.6,
      size.width,
      size.height * 0.56,
    );
    midHillPath.lineTo(size.width, size.height);
    midHillPath.lineTo(0, size.height);
    midHillPath.close();

    final midHillPaint = Paint()
      ..color = const Color(0xFF87CEEB)
      ..style = PaintingStyle.fill;

    canvas.drawPath(midHillPath, midHillPaint);

    // Near hill (light mint)
    final nearHillPath = Path();
    nearHillPath.moveTo(0, size.height * 0.65);
    nearHillPath.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.58,
      size.width * 0.5,
      size.height * 0.62,
    );
    nearHillPath.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.66,
      size.width,
      size.height * 0.63,
    );
    nearHillPath.lineTo(size.width, size.height);
    nearHillPath.lineTo(0, size.height);
    nearHillPath.close();

    final nearHillPaint = Paint()
      ..color = const Color(0xFF98FB98)
      ..style = PaintingStyle.fill;

    canvas.drawPath(nearHillPath, nearHillPaint);
  }

  void _drawGrassTexture(Canvas canvas, Size size) {
    final grassPaint = Paint()
      ..color = const Color(0xFF6FBF6F).withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 50; i++) {
      final x = (i * size.width / 50) + (animationValue * 5);
      final startY = size.height * 0.7 + (i % 3) * 20;
      canvas.drawLine(
        Offset(x % size.width, startY),
        Offset(x % size.width, startY + 10),
        grassPaint,
      );
    }
  }

  void _drawTrees(Canvas canvas, Size size) {
    // Left tree
    _drawTree(canvas, size.width * 0.15, size.height * 0.68, 0.8);

    // Right tree
    _drawTree(canvas, size.width * 0.82, size.height * 0.7, 1.0);
  }

  void _drawTree(Canvas canvas, double x, double y, double scale) {
    // Tree trunk
    final trunkPaint = Paint()
      ..color = const Color(0xFF8B4513)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y + 30 * scale),
          width: 15 * scale,
          height: 60 * scale,
        ),
        Radius.circular(5 * scale),
      ),
      trunkPaint,
    );

    // Tree foliage (3 circles)
    final foliagePaint = Paint()
      ..color = const Color(0xFF228B22)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(x, y), 25 * scale, foliagePaint);
    canvas.drawCircle(
      Offset(x - 15 * scale, y + 10 * scale),
      20 * scale,
      foliagePaint,
    );
    canvas.drawCircle(
      Offset(x + 15 * scale, y + 10 * scale),
      20 * scale,
      foliagePaint,
    );

    // Lighter green highlights
    final highlightPaint = Paint()
      ..color = const Color(0xFF32CD32).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(x - 8 * scale, y - 8 * scale),
      12 * scale,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(NatureBackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Custom Painter for Clouds
class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    // Main cloud body (3 overlapping circles)
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.5),
      size.height * 0.35,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.4),
      size.height * 0.4,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.5),
      size.height * 0.35,
      cloudPaint,
    );

    // Bottom connecting shape
    final cloudPath = Path();
    cloudPath.moveTo(size.width * 0.1, size.height * 0.6);
    cloudPath.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.75,
      size.width * 0.5,
      size.height * 0.7,
    );
    cloudPath.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.75,
      size.width * 0.9,
      size.height * 0.6,
    );
    cloudPath.lineTo(size.width * 0.9, size.height * 0.4);
    cloudPath.lineTo(size.width * 0.1, size.height * 0.4);
    cloudPath.close();

    canvas.drawPath(cloudPath, cloudPaint);
  }

  @override
  bool shouldRepaint(CloudPainter oldDelegate) => false;
}
