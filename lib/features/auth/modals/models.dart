// Grade Model
class Grade {
  final String id;
  final String name;
  final String? description;
  final String? coverImageUrl;
  final String? color;

  Grade({
    required this.id,
    required this.name,
    this.description,
    this.coverImageUrl,
    this.color,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      coverImageUrl: json['coverImageUrl'],
      color: json['color'],
    );
  }
}

// Subject Model
class Subject {
  final String id;
  final String name;
  final String? description;
  final String? coverImageUrl;
  final String? color;
  final String? gradeId;

  Subject({
    required this.id,
    required this.name,
    this.description,
    this.coverImageUrl,
    this.color,
    this.gradeId,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      coverImageUrl: json['coverImageUrl'],
      color: json['color'],
      gradeId: json['gradeId'],
    );
  }
}

// Lesson Model
class Lesson {
  final String id;
  final String name;
  final String? description;
  final String? coverImageUrl;
  final String? color;
  final String? subjectId;
  final String? gradeId;

  Lesson({
    required this.id,
    required this.name,
    this.description,
    this.coverImageUrl,
    this.color,
    this.subjectId,
    this.gradeId,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      coverImageUrl: json['coverImageUrl'],
      color: json['color'],
      subjectId: json['subjectId'],
      gradeId: json['gradeId'],
    );
  }
}

// Quiz Model
class Quiz {
  final String id;
  final String name;
  final String? description;
  final String? thumbnail;
  final String? color;
  final int? timeLimit;
  final int? passingScore;
  final bool isPublished;
  final bool shuffleQuestions;
  final bool showCorrectAnswers;
  final bool allowRetakes;
  final int? maxAttempts;
  final String? lessonId;
  final String? subjectId;
  final int questionCount;

  Quiz({
    required this.id,
    required this.name,
    this.description,
    this.thumbnail,
    this.color,
    this.timeLimit,
    this.passingScore,
    required this.isPublished,
    required this.shuffleQuestions,
    required this.showCorrectAnswers,
    required this.allowRetakes,
    this.maxAttempts,
    this.lessonId,
    this.subjectId,
    this.questionCount = 0,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      thumbnail: json['thumbnail'],
      color: json['color'],
      timeLimit: json['timeLimit'],
      passingScore: json['passingScore'],
      isPublished: json['isPublished'] ?? true,
      shuffleQuestions: json['shuffleQuestions'] ?? true,
      showCorrectAnswers: json['showCorrectAnswers'] ?? true,
      allowRetakes: json['allowRetakes'] ?? true,
      maxAttempts: json['maxAttempts'],
      lessonId: json['lessonId'],
      subjectId: json['subjectId'],
      questionCount: json['_count']?['questions'] ?? 0,
    );
  }
}

// Question Model
class Question {
  final String id;
  final String? quizId;
  final String text;
  final String type;
  final String? explanation;
  final int points;
  final int orderIndex;
  final bool isRequired;
  final List<dynamic>? mediaUrl;
  final String options;
  final String correctAnswer;

  Question({
    required this.id,
    this.quizId,
    required this.text,
    required this.type,
    this.explanation,
    required this.points,
    required this.orderIndex,
    required this.isRequired,
    this.mediaUrl,
    required this.options,
    required this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      quizId: json['quizId'],
      text: json['text'],
      type: json['type'],
      explanation: json['explanation'],
      points: json['points'],
      orderIndex: json['orderIndex'],
      isRequired: json['isRequired'] ?? true,
      mediaUrl: json['mediaUrl'],
      options: json['options'],
      correctAnswer: json['correctAnswer'],
    );
  }
}

// Attempt Model
class Attempt {
  final String id;
  final String? quizId;
  final String? userId;
  final double? score;
  final int? totalPoints;
  final int? earnedPoints;
  final int? passingScore;
  final bool? passed;
  final int? timeSpent;
  final int attemptNumber;
  final String startedAt;
  final String? completedAt;

  Attempt({
    required this.id,
    this.quizId,
    this.userId,
    this.score,
    this.totalPoints,
    this.earnedPoints,
    this.passingScore,
    this.passed,
    this.timeSpent,
    required this.attemptNumber,
    required this.startedAt,
    this.completedAt,
  });

  factory Attempt.fromJson(Map<String, dynamic> json) {
    return Attempt(
      id: json['id'],
      quizId: json['quizId'],
      userId: json['userId'],
      score: json['score']?.toDouble(),
      totalPoints: json['totalPoints'],
      earnedPoints: json['earnedPoints'],
      passingScore: json['passingScore'],
      passed: json['passed'],
      timeSpent: json['timeSpent'],
      attemptNumber: json['attemptNumber'],
      startedAt: json['startedAt'],
      completedAt: json['completedAt'],
    );
  }
}

// Result Model
class QuizResult {
  final String questionId;
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final int points;
  final int earnedPoints;
  final String? explanation;

  QuizResult({
    required this.questionId,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.points,
    required this.earnedPoints,
    this.explanation,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      questionId: json['questionId'],
      question: json['question'],
      userAnswer: json['userAnswer'],
      correctAnswer: json['correctAnswer'],
      isCorrect: json['isCorrect'],
      points: json['points'],
      earnedPoints: json['earnedPoints'],
      explanation: json['explanation'],
    );
  }
}