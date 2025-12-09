import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wisby_2/app_theme.dart';
import 'package:wisby_2/features/auth/screens/login_screen.dart';
import 'package:wisby_2/features/auth/screens/sign_up_screen.dart';
import 'package:wisby_2/features/grade/screens/home_screen.dart';
import 'package:wisby_2/features/lessons/screens/lesson_list_screen.dart';
import 'package:wisby_2/features/lessons/screens/lesson_past_paper_screen.dart';
import 'package:wisby_2/features/quiz/screens/leaderboard_screen.dart';
import 'package:wisby_2/features/quiz/screens/quiz_screen.dart';
import 'package:wisby_2/features/quiz/screens/result_screen.dart';
import 'package:wisby_2/features/subject/screens/subject_list_screen.dart';

void main() {
  // Ensure binding initialized before any async work or error handlers
  WidgetsFlutterBinding.ensureInitialized();

  // Catch Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    // Forward to default handler which prints to console in debug
    FlutterError.presentError(details);
    // Also print so tooling definitely captures it
    // ignore: avoid_print
    print('FlutterError caught: ${details.exceptionAsString()}');
  };

  // Catch any uncaught async errors
  runZonedGuarded(
    () {
      runApp(const ProviderScope(child: MyApp()));
    },
    (error, stack) {
      // ignore: avoid_print
      print('Uncaught error (zone): $error');
      // ignore: avoid_print
      print(stack);
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/subjects/:gradeId',
        builder: (context, state) {
          final gradeId = state.pathParameters['gradeId']!;
          return SubjectListScreen(gradeId: gradeId);
        },
      ),
      GoRoute(
        path: '/lessons-past-papers/:subjectId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          return LessonPastPaperScreen(subjectId: subjectId);
        },
      ),
      GoRoute(
        path: '/lessons/:subjectId/list',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          return LessonListScreen(subjectId: subjectId);
        },
      ),

      GoRoute(
        path: '/quiz/:quizId',
        builder: (context, state) {
          final quizId = state.pathParameters['quizId']!;
          final lessonId = state.uri.queryParameters['lessonId'];
          return QuizScreen(quizId: quizId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/result/:attemptId',
        builder: (context, state) {
          final attemptId = state.pathParameters['attemptId']!;
          final quizId = state.uri.queryParameters['quizId']!;
          return ResultScreen(attemptId: attemptId, quizId: quizId);
        },
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
    ],
  );
});

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Quiz App',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
