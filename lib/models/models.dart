// Modèle représentant une entrée dans l'emploi du temps
class Schedule {
  String id;
  String courseId;
  String teacherId;
  String dayOfWeek; // Lundi, Mardi, Mercredi...
  String startTime; // Ex: 08:00
  String endTime; // Ex: 10:00
  String room; // Salle de cours
  String type; // CM, TD, TP

  Schedule({
    required this.id,
    required this.courseId,
    required this.teacherId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.type,
  });
}

// Modèle représentant le paiement de frais académiques d'un étudiant
class Payment {
  String id;
  String studentId;
  double amount; // Montant payé
  double totalDue; // Montant total dû
  DateTime paymentDate;
  String status; // 'paid', 'partial', 'unpaid'
  String academicYear; // Ex: 2024-2025
  String description;

  Payment({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.totalDue,
    required this.paymentDate,
    required this.status,
    required this.academicYear,
    this.description = '',
  });

  // Calcule le montant restant à payer
  double get remainingAmount => totalDue - amount;

  // Vérifie si le paiement est complet
  bool get isPaid => status == 'paid';
}

// Modèle représentant la note d'un étudiant dans un cours
class Grade {
  String id;
  String studentId;
  String courseId;
  double? continuousAssessment; // Note de contrôle continu (sur 20)
  double? examGrade; // Note d'examen final (sur 20)
  String academicYear;
  String semester;

  Grade({
    required this.id,
    required this.studentId,
    required this.courseId,
    this.continuousAssessment,
    this.examGrade,
    required this.academicYear,
    required this.semester,
  });

  // Calcule la moyenne pondérée (CC 40%, Examen 60%)
  double? get average {
    if (continuousAssessment == null && examGrade == null) return null;
    if (continuousAssessment == null) return examGrade;
    if (examGrade == null) return continuousAssessment;
    return (continuousAssessment! * 0.4) + (examGrade! * 0.6);
  }

  // Détermine la mention selon la moyenne
  String get mention {
    final avg = average;
    if (avg == null) return '-';
    if (avg >= 16) return 'Très Bien';
    if (avg >= 14) return 'Bien';
    if (avg >= 12) return 'Assez Bien';
    if (avg >= 10) return 'Passable';
    return 'Insuffisant';
  }

  bool get isPassed => (average ?? 0) >= 10;
}

// Modèle représentant une présence/absence d'un étudiant
class Attendance {
  String id;
  String studentId;
  String courseId;
  DateTime date;
  bool isPresent; // true = présent, false = absent
  bool isJustified; // true = absence justifiée
  String? reason; // Motif de l'absence

  Attendance({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.date,
    required this.isPresent,
    this.isJustified = false,
    this.reason,
  });

  // Vérifie si l'absence est injustifiée
  bool get isUnjustifiedAbsence => !isPresent && !isJustified;
}

// Modèle représentant un élément du syllabus d'un cours
class SyllabusItem {
  String id;
  String courseId;
  int weekNumber; // Numéro de la semaine
  String topic; // Thème abordé
  String description; // Description détaillée
  bool isCompleted; // Si le chapitre a été couvert
  List<String> resources; // Références bibliographiques

  SyllabusItem({
    required this.id,
    required this.courseId,
    required this.weekNumber,
    required this.topic,
    required this.description,
    this.isCompleted = false,
    this.resources = const [],
  });
}

// Modèle représentant une séance d'enseignement effectuée
class TeachingSession {
  String id;
  String courseId;
  String teacherId;
  DateTime sessionDate;
  double hoursCompleted; // Nombre d'heures réalisées lors de la séance
  String topic; // Sujet de la séance
  String notes; // Observations de l'enseignant

  TeachingSession({
    required this.id,
    required this.courseId,
    required this.teacherId,
    required this.sessionDate,
    required this.hoursCompleted,
    required this.topic,
    this.notes = '',
  });
}

// Types de devoir ou examen
enum AssignmentType { tp, exam, quiz, project }

// Modèle représentant un devoir ou examen
class Assignment {
  String id;
  String courseId;
  String title;
  AssignmentType type;
  DateTime dueDate;
  double totalPoints; // Barème total
  String instructions;
  bool isPublished;

  Assignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.type,
    required this.dueDate,
    required this.totalPoints,
    this.instructions = '',
    this.isPublished = false,
  });

  // Libellé lisible du type
  String get typeLabel {
    switch (type) {
      case AssignmentType.tp:
        return 'Travaux Pratiques';
      case AssignmentType.exam:
        return 'Examen';
      case AssignmentType.quiz:
        return 'Quiz';
      case AssignmentType.project:
        return 'Projet';
    }
  }
}
