import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wisby_2/features/auth/modals/models.dart';
import 'package:wisby_2/features/auth/screens/login_screen.dart';


// Provider for quiz results
final quizResultsProvider = FutureProvider.family<Map<String, dynamic>, ({String quizId, String attemptId})>((ref, params) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.fetchQuizResults(params.quizId, params.attemptId);
});

class ResultScreen extends ConsumerWidget {
  final String attemptId;
  final String quizId;

  const ResultScreen({super.key, required this.attemptId, required this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(quizResultsProvider((quizId: quizId, attemptId: attemptId)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: resultsAsync.when(
        data: (data) {
          final attemptData = data['attempt'];
          final attempt = Attempt.fromJson(attemptData);
          final resultsList = (data['results'] as List?)?.map((r) => QuizResult.fromJson(r)).toList() ?? [];

          final passed = attempt.passed ?? false;
          final score = attempt.score ?? 0;
          final earnedPoints = attempt.earnedPoints ?? 0;
          final totalPoints = attempt.totalPoints ?? 0;

          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  color: passed ? Colors.green[100] : Colors.red[100],
                  child: Column(
                    children: [
                      Icon(
                        passed ? Icons.check_circle : Icons.cancel,
                        size: 80,
                        color: passed ? Colors.green : Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        passed ? 'Passed!' : 'Failed',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: passed ? Colors.green[800] : Colors.red[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Score: ${score.toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 24),
                      ),
                      Text(
                        'Points: $earnedPoints / $totalPoints',
                        style: const TextStyle(fontSize: 18),
                      ),
                      if (attempt.passingScore != null)
                        Text(
                          'Passing Score: ${attempt.passingScore}%',
                          style: const TextStyle(fontSize: 16),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Question Results',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ...resultsList.asMap().entries.map((entry) {
                        final index = entry.key;
                        final result = entry.value;
                        return _ResultCard(result: result, questionNumber: index + 1);
                      }).toList(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => context.go('/home'),
                          child: const Text('Back to Home'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => context.push('/leaderboard'),
                          child: const Text('View Leaderboard'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error loading results: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(quizResultsProvider((quizId: quizId, attemptId: attemptId))),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final QuizResult result;
  final int questionNumber;

  const _ResultCard({required this.result, required this.questionNumber});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  result.isCorrect ? Icons.check_circle : Icons.cancel,
                  color: result.isCorrect ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Question $questionNumber',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${result.earnedPoints}/${result.points} pts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(result.question),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: result.isCorrect ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your answer: ${result.userAnswer}',
                    style: TextStyle(
                      color: result.isCorrect ? Colors.green[800] : Colors.red[800],
                    ),
                  ),
                  if (!result.isCorrect) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Correct answer: ${result.correctAnswer}',
                      style: TextStyle(color: Colors.green[800]),
                    ),
                  ],
                ],
              ),
            ),
            if (result.explanation != null && result.explanation!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explanation:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(result.explanation!),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}