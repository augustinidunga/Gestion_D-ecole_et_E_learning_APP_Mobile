// ==========================================
// MODÈLES DE BASE ET UTILISATEURS
// ==========================================

enum Role { student, teacher, admin }

extension RoleX on Role {
  String get label => switch (this) {
        Role.student => 'Étudiant',
        Role.teacher => 'Enseignant',
        Role.admin => 'Administrateur',
      };
}

class SchoolClass {
  final String id, name;
  const SchoolClass(this.id, this.name);
}

class AppUser {
  final String id;
  String name, email, password;
  final Role role;
  String? classId;
  String? title;
  bool active;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.classId,
    this.title,
    this.active = true,
  });

  String get initials {
    final p = name.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
  }
}

// ==========================================
// COURS ET LEÇONS
// ==========================================

class Lesson {
  final String id, title;
  final bool isVideo;
  final bool isPhoto;
  final String info;
  final String? url;
  final String? localPath;
  final String? meetingLink;
  final int size;
  final DateTime uploadedAt;
  
  Lesson(this.id, this.title, this.isVideo, this.info,
      {this.url,
      this.localPath,
      this.meetingLink,
      this.isPhoto = false,
      this.size = 0,
      DateTime? uploadedAt})
      : uploadedAt = uploadedAt ?? DateTime.now();
}

class Course {
  final String id, title, subject, teacherId, classId;
  final String description;
  final List<Lesson> lessons;
  final String? fileUrl;
  
  Course({
    required this.id,
    required this.title,
    required this.subject,
    required this.teacherId,
    required this.classId,
    this.description = '',
    List<Lesson>? lessons,
    required this.fileUrl,
  }) : lessons = lessons != null ? List<Lesson>.of(lessons) : <Lesson>[];

  //  AJOUT : Pour lire les cours depuis Django
  factory Course.fromApiJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      subject: json['subject'] ?? '',
      teacherId: json['teacher']?.toString() ?? '',
      classId: json['school_class']?.toString() ?? '',
      description: json['description'] ?? '',
      fileUrl: json['file_url'] ?? '',
    );
  }
}

// ==========================================
// QUIZ, QUESTIONS ET TENTATIVES (API)
// ==========================================

class Question {
  final String? id;
  final String text;
  final List<String> options;
  final int correct;
  final List<int>? choiceIds;

  const Question({
    this.id,
    required this.text,
    required this.options,
    required this.correct,
    this.choiceIds,
  });

  // ✅ AJOUT : Pour lire les questions depuis Django
  factory Question.fromApiJson(Map<String, dynamic> json) {
    final choices = json['choices'] as List? ?? [];
    final options = choices.map((c) => c['text'].toString()).toList();
    
    // Trouver l'index de la bonne réponse
    int correctIndex = 0;
    for (int i = 0; i < choices.length; i++) {
      if (choices[i]['is_correct'] == true) {
        correctIndex = i;
        break;
      }
    }

    return Question(
      id: json['id'].toString(),
      text: json['text'] ?? '',
      options: options,
      correct: correctIndex,
      choiceIds: choices.map<int>((c) => c['id'] as int).toList(),
    );
  }
}

class Quiz {
  final String id, courseId, title;
  final DateTime due;
  final List<Question> questions;
  final int durationMinutes;
  final int maxAttempts;
  
  //  AJOUTS pour correspondre à ton API Django
  final String description;
  final String kind;
  final bool isPublished;
  final double totalPoints;
  final int questionCount;

  const Quiz(
    this.id,
    this.courseId,
    this.title,
    this.due,
    this.questions, {
    this.durationMinutes = 30,
    this.maxAttempts = 1,
    this.description = '',
    this.kind = 'quiz',
    this.isPublished = false,
    this.totalPoints = 0.0,
    this.questionCount = 0,
  });

  // ✅ AJOUT : Pour lire les Quiz depuis Django
  factory Quiz.fromApiJson(Map<String, dynamic> json) {
    // Gestion de la date (peut être null si pas de date limite)
    DateTime parsedDue = DateTime.now().add(const Duration(days: 7));
    if (json['due_date'] != null) {
      parsedDue = DateTime.parse(json['due_date']);
    }

    // Gestion des questions si présentes (dans le détail)
    List<Question> parsedQuestions = [];
    if (json['questions'] != null) {
      parsedQuestions = (json['questions'] as List)
          .map((q) => Question.fromApiJson(q))
          .toList();
    }

    return Quiz(
      json['id'].toString(),
      json['course'].toString(),
      json['title'] ?? 'Sans titre',
      parsedDue,
      parsedQuestions,
      durationMinutes: json['duration_minutes'] ?? 0,
      maxAttempts: json['max_attempts'] ?? 1,
      description: json['description'] ?? '',
      kind: json['kind'] ?? 'quiz',
      isPublished: json['is_published'] ?? false,
      totalPoints: double.tryParse(json['total_points'].toString()) ?? 0.0,
      questionCount: json['question_count'] ?? 0,
    );
  }
}

class Attempt {
  final String id, quizId, studentId;
  final List<int> answers;
  final double score;
  final DateTime date;
  final int warnings;
  bool synced;
  
  // ✅ AJOUTS pour l'API Django
  final String status;
  final double maxScore;
  final DateTime? submittedAt;

  Attempt(
    this.id, 
    this.quizId, 
    this.studentId, 
    this.answers, 
    this.score,
    this.date, 
    this.warnings, {
    this.synced = true,
    this.status = 'in_progress',
    this.maxScore = 0.0,
    this.submittedAt,
  });

  // ✅ AJOUT : Pour lire les tentatives depuis Django
  factory Attempt.fromApiJson(Map<String, dynamic> json) {
    return Attempt(
      json['id'].toString(),
      json['quiz'].toString(),
      json['student'].toString(),
      [], // Les réponses sont complexes, on les gère à part si besoin
      double.tryParse(json['score']?.toString() ?? '0') ?? 0.0,
      json['started_at'] != null ? DateTime.parse(json['started_at']) : DateTime.now(),
      0, // Alertes
      status: json['status'] ?? 'in_progress',
      maxScore: double.tryParse(json['max_score']?.toString() ?? '0') ?? 0.0,
      submittedAt: json['submitted_at'] != null ? DateTime.parse(json['submitted_at']) : null,
    );
  }
}

// ==========================================
// NOTES, FACTURES ET NOTIFICATIONS
// ==========================================

class ManualGrade {
  final String id, studentId, courseId, label, teacherId;
  final double value;
  final DateTime date;
  const ManualGrade(this.id, this.studentId, this.courseId, this.label,
      this.value, this.date, this.teacherId);
}

class GradeEntry {
  final String label, courseTitle;
  final double value;
  final DateTime date;
  final bool isQuiz;
  const GradeEntry(
      this.label, this.courseTitle, this.value, this.date, this.isQuiz);
}

class Invoice {
  final String id, studentId, label;
  final int amount;
  final DateTime due;
  bool paid;
  DateTime? paidOn;
  String? receipt, method;
  Invoice(this.id, this.studentId, this.label, this.amount, this.due,
      {this.paid = false, this.paidOn, this.receipt, this.method});
}

class AppNotif {
  final String id, title, body, type;
  final DateTime date;
  final Role? role;
  final String? userId, classId, refId;
  const AppNotif(this.id, this.title, this.body, this.type, this.date,
      {this.role, this.userId, this.classId, this.refId});
}

// ==========================================
// EMPLOI DU TEMPS ET CHAT
// ==========================================

class Slot {
  final String classId, start, end, subject, room, teacher;
  final int weekday;
  final String? meetingLink;
  const Slot(this.classId, this.weekday, this.start, this.end, this.subject,
      this.room, this.teacher,
      {this.meetingLink});
}

class ChatMessage {
  final String id, senderId;
  final String? receiverId, classId;
  final String text;
  final DateTime date;
  bool read;
  ChatMessage(this.id, this.senderId, this.text, this.date,
      {this.receiverId, this.classId, this.read = false});
}

// ==========================================
// DEVOIRS ET SOUMISSIONS
// ==========================================

class RubricCriterion {
  final String label;
  final double weight;
  final double? score;
  const RubricCriterion(this.label, this.weight, {this.score});
  
  RubricCriterion copyWith({double? score}) =>
      RubricCriterion(label, weight, score: score ?? this.score);
}

class Assignment {
  final String id, courseId, title, description, teacherId;
  final DateTime due;
  final bool isGroup;
  final List<String> groupMembers;
  final Map<String, String> groupRoles;
  final List<RubricCriterion> rubric;
  final String submissionType;
  final int maxSizeMb;
  final double latePenaltyPerDay;
  
  const Assignment(this.id, this.courseId, this.title, this.description,
      this.due, this.teacherId,
      {this.isGroup = false,
      this.groupMembers = const [],
      this.groupRoles = const {},
      this.rubric = const [],
      this.submissionType = 'text',
      this.maxSizeMb = 10,
      this.latePenaltyPerDay = 0});
}

class SubmissionVersion {
  final String content;
  final List<String> attachments;
  final DateTime date;
  const SubmissionVersion(this.content, this.attachments, this.date);
}

class Submission {
  final String id, assignmentId, studentId;
  String content;
  DateTime date;
  double? grade;
  String? feedback;
  List<String> attachments;
  List<SubmissionVersion> versions;
  List<RubricCriterion> rubricScores;
  List<String> contributors;
  Map<String, double> memberGrades;
  Map<String, String> memberFeedback;
  bool synced;
  
  Submission(
      this.id, this.assignmentId, this.studentId, this.content, this.date,
      {this.grade,
      this.feedback,
      this.attachments = const [],
      this.versions = const [],
      this.rubricScores = const [],
      this.contributors = const [],
      this.memberGrades = const {},
      this.memberFeedback = const {},
      this.synced = true});
}

// ==========================================
// PRÉSENCES ET BOURSES
// ==========================================

class AttendanceRecord {
  final String id, classId, studentId;
  final DateTime date;
  bool present;
  final String? note;
  
  AttendanceRecord(
      this.id, this.classId, this.studentId, this.date, this.present,
      {this.note});
}

class Scholarship {
  final String id, studentId, label;
  final int discount;
  final DateTime grantedOn;
  const Scholarship(
      this.id, this.studentId, this.label, this.discount, this.grantedOn);
}