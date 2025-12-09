import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:wisby_2/features/auth/modals/models.dart';
import 'package:wisby_2/features/auth/screens/login_screen.dart';


// Provider for quiz data
final quizDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, quizId) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.fetchQuizToTake(quizId);
});

// Provider for quiz attempt
final quizAttemptProvider = FutureProvider.family<Attempt, String>((ref, quizId) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.startQuizAttempt(quizId);
});

// Provider for user answers
final userAnswersProvider = StateNotifierProvider<UserAnswersNotifier, Map<String, String>>((ref) {
  return UserAnswersNotifier();
});

class UserAnswersNotifier extends StateNotifier<Map<String, String>> {
  UserAnswersNotifier() : super({});

  void setAnswer(String questionId, String answer) {
    state = {...state, questionId: answer};
  }

  void clear() {
    state = {};
  }
}

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;
  final String? lessonId;

  const QuizScreen({super.key, required this.quizId, this.lessonId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  bool _isSubmitting = false;

  Future<void> _submitQuiz(Attempt attempt, List<Question> questions) async {
    setState(() => _isSubmitting = true);

    try {
      final answers = ref.read(userAnswersProvider);
      final answersList = answers.entries.map((e) => {'questionId': e.key, 'answer': e.value}).toList();

      final apiService = ref.read(apiServiceProvider);
      await apiService.submitQuizAttempt(widget.quizId, attempt.id, answersList);

      if (mounted) {
        context.go('/result/${attempt.id}?quizId=${widget.quizId}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizDataAsync = ref.watch(quizDataProvider(widget.quizId));
    final attemptAsync = ref.watch(quizAttemptProvider(widget.quizId));

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: quizDataAsync.when(
        data: (quizData) {
          final quiz = Quiz.fromJson(quizData);
          final questions = (quizData['questions'] as List?)?.map((q) => Question.fromJson(q)).toList() ?? [];

          if (questions.isEmpty) {
            return const Center(child: Text('No questions available'));
          }

          return attemptAsync.when(
            data: (attempt) {
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.blue[50],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(quiz.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        if (quiz.description != null) Text(quiz.description!),
                        Text('Questions: ${questions.length}'),
                        if (quiz.timeLimit != null) Text('Time limit: ${quiz.timeLimit} minutes'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        return _QuestionCard(
                          question: questions[index],
                          questionNumber: index + 1,
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : () => _submitQuiz(attempt, questions),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Submit Quiz'),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error starting quiz: $error')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error loading quiz: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(quizDataProvider(widget.quizId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends ConsumerWidget {
  final Question question;
  final int questionNumber;

  const _QuestionCard({required this.question, required this.questionNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAnswer = ref.watch(userAnswersProvider)[question.id];
    
    List<String> options = [];
    try {
      final decoded = jsonDecode(question.options);
      if (decoded is List) {
        options = decoded.cast<String>();
      }
    } catch (e) {
      options = [];
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question $questionNumber',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            Text(question.text, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ...options.asMap().entries.map((entry) {
              final optionIndex = entry.key;
              final optionText = entry.value;
              final optionValue = optionIndex.toString();

              return RadioListTile<String>(
                title: Text(optionText),
                value: optionValue,
                groupValue: userAnswer,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(userAnswersProvider.notifier).setAnswer(question.id, value);
                  }
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}