import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/teacher.dart';
import '../models/course.dart';
import '../models/models.dart';

/// AppData est le magasin de données central de l'application.
/// Toutes les données sont stockées en mémoire via des listes Dart.
/// Il étend ChangeNotifier pour notifier les widgets des changements.
class AppData extends ChangeNotifier {
  // ─── Listes de données ───────────────────────────────────────────────────
  List<Student> students = [];
  List<Teacher> teachers = [];
  List<Course> courses = [];
  List<Schedule> schedules = [];
  List<Payment> payments = [];
  List<Grade> grades = [];
  List<Attendance> attendances = [];
  List<SyllabusItem> syllabusItems = [];
  List<TeachingSession> teachingSessions = [];
  List<Assignment> assignments = [];

  // ─── Compteurs d'ID ──────────────────────────────────────────────────────
  int _studentIdCounter = 1;
  int _teacherIdCounter = 1;
  int _courseIdCounter = 1;
  int _scheduleIdCounter = 1;
  int _paymentIdCounter = 1;
  int _gradeIdCounter = 1;
  int _attendanceIdCounter = 1;
  int _syllabusIdCounter = 1;
  int _sessionIdCounter = 1;
  int _assignmentIdCounter = 1;

  // ─── Générateurs d'ID ────────────────────────────────────────────────────
  String _nextStudentId() => (_studentIdCounter++).toString().padLeft(3, '0');
  String _nextTeacherId() => (_teacherIdCounter++).toString().padLeft(3, '0');
  String _nextCourseId() => (_courseIdCounter++).toString().padLeft(3, '0');
  String _nextScheduleId() => (_scheduleIdCounter++).toString().padLeft(3, '0');
  String _nextPaymentId() => (_paymentIdCounter++).toString().padLeft(3, '0');
  String _nextGradeId() => (_gradeIdCounter++).toString().padLeft(3, '0');
  String _nextAttendanceId() =>
      (_attendanceIdCounter++).toString().padLeft(3, '0');
  String _nextSyllabusId() => (_syllabusIdCounter++).toString().padLeft(3, '0');
  String _nextSessionId() => (_sessionIdCounter++).toString().padLeft(3, '0');
  String _nextAssignmentId() =>
      (_assignmentIdCounter++).toString().padLeft(3, '0');

  AppData() {
    _seedData(); // Initialisation avec des données de démonstration
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES ÉTUDIANTS
  // ═══════════════════════════════════════════════════════════════════════════

  void addStudent(Student s) {
    s.id = _nextStudentId();
    students.add(s);
    notifyListeners();
  }

  void updateStudent(Student updated) {
    final idx = students.indexWhere((s) => s.id == updated.id);
    if (idx != -1) {
      students[idx] = updated;
      notifyListeners();
    }
  }

  void deleteStudent(String id) {
    students.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES ENSEIGNANTS
  // ═══════════════════════════════════════════════════════════════════════════

  void addTeacher(Teacher t) {
    t.id = _nextTeacherId();
    teachers.add(t);
    notifyListeners();
  }

  void updateTeacher(Teacher updated) {
    final idx = teachers.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      teachers[idx] = updated;
      notifyListeners();
    }
  }

  void deleteTeacher(String id) {
    teachers.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES COURS
  // ═══════════════════════════════════════════════════════════════════════════

  void addCourse(Course c) {
    c.id = _nextCourseId();
    courses.add(c);
    notifyListeners();
  }

  void updateCourse(Course updated) {
    final idx = courses.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      courses[idx] = updated;
      notifyListeners();
    }
  }

  void deleteCourse(String id) {
    courses.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES PAIEMENTS
  // ═══════════════════════════════════════════════════════════════════════════

  void addPayment(Payment p) {
    p.id = _nextPaymentId();
    payments.add(p);
    notifyListeners();
  }

  void updatePayment(Payment updated) {
    final idx = payments.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      payments[idx] = updated;
      notifyListeners();
    }
  }

  /// Retourne le paiement d'un étudiant pour l'année en cours
  Payment? getStudentPayment(String studentId, String year) {
    try {
      return payments.firstWhere(
        (p) => p.studentId == studentId && p.academicYear == year,
      );
    } catch (_) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES NOTES
  // ═══════════════════════════════════════════════════════════════════════════

  void addGrade(Grade g) {
    g.id = _nextGradeId();
    grades.add(g);
    notifyListeners();
  }

  void updateGrade(Grade updated) {
    final idx = grades.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      grades[idx] = updated;
      notifyListeners();
    }
  }

  /// Retourne toutes les notes d'un étudiant
  List<Grade> getStudentGrades(String studentId) {
    return grades.where((g) => g.studentId == studentId).toList();
  }

  /// Retourne la note d'un étudiant pour un cours donné
  Grade? getStudentCourseGrade(String studentId, String courseId) {
    try {
      return grades.firstWhere(
        (g) => g.studentId == studentId && g.courseId == courseId,
      );
    } catch (_) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES PRÉSENCES
  // ═══════════════════════════════════════════════════════════════════════════

  void addAttendance(Attendance a) {
    a.id = _nextAttendanceId();
    attendances.add(a);
    notifyListeners();
  }

  void updateAttendance(Attendance updated) {
    final idx = attendances.indexWhere((a) => a.id == updated.id);
    if (idx != -1) {
      attendances[idx] = updated;
      notifyListeners();
    }
  }

  /// Compte les absences injustifiées d'un étudiant pour un cours
  int countUnjustifiedAbsences(String studentId, String courseId) {
    return attendances
        .where((a) =>
            a.studentId == studentId &&
            a.courseId == courseId &&
            a.isUnjustifiedAbsence)
        .length;
  }

  /// Règle académique : plus de 3 absences injustifiées = inéligible aux examens
  bool isExamEligible(String studentId, String courseId) {
    return countUnjustifiedAbsences(studentId, courseId) <= 3;
  }

  /// Retourne toutes les présences d'un étudiant pour un cours
  List<Attendance> getStudentCourseAttendances(
      String studentId, String courseId) {
    return attendances
        .where((a) => a.studentId == studentId && a.courseId == courseId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DU SYLLABUS
  // ═══════════════════════════════════════════════════════════════════════════

  void addSyllabusItem(SyllabusItem item) {
    item.id = _nextSyllabusId();
    syllabusItems.add(item);
    notifyListeners();
  }

  void updateSyllabusItem(SyllabusItem updated) {
    final idx = syllabusItems.indexWhere((s) => s.id == updated.id);
    if (idx != -1) {
      syllabusItems[idx] = updated;
      notifyListeners();
    }
  }

  void deleteSyllabusItem(String id) {
    syllabusItems.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  /// Retourne les éléments du syllabus d'un cours, triés par semaine
  List<SyllabusItem> getCourseSyllabus(String courseId) {
    return syllabusItems.where((s) => s.courseId == courseId).toList()
      ..sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES SÉANCES D'ENSEIGNEMENT
  // ═══════════════════════════════════════════════════════════════════════════

  void addTeachingSession(TeachingSession ts) {
    ts.id = _nextSessionId();
    teachingSessions.add(ts);
    notifyListeners();
  }

  /// Calcule les heures réalisées par un enseignant pour un cours
  double getCompletedHours(String teacherId, String courseId) {
    return teachingSessions
        .where((ts) => ts.teacherId == teacherId && ts.courseId == courseId)
        .fold(0.0, (sum, ts) => sum + ts.hoursCompleted);
  }

  /// Calcule les heures restantes pour un cours
  double getRemainingHours(String teacherId, String courseId) {
    final course = courses.firstWhere(
      (c) => c.id == courseId,
      orElse: () => Course(
        id: '',
        name: '',
        code: '',
        department: '',
        promotion: '',
        teacherId: '',
        totalHours: 0,
        credits: 0,
        semester: '',
      ),
    );
    final completed = getCompletedHours(teacherId, courseId);
    return (course.totalHours - completed)
        .clamp(0, course.totalHours.toDouble());
  }

  /// Retourne les séances d'un enseignant pour un cours
  List<TeachingSession> getTeacherCourseSessions(
      String teacherId, String courseId) {
    return teachingSessions
        .where((ts) => ts.teacherId == teacherId && ts.courseId == courseId)
        .toList()
      ..sort((a, b) => b.sessionDate.compareTo(a.sessionDate));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES DEVOIRS ET EXAMENS
  // ═══════════════════════════════════════════════════════════════════════════

  void addAssignment(Assignment a) {
    a.id = _nextAssignmentId();
    assignments.add(a);
    notifyListeners();
  }

  void updateAssignment(Assignment updated) {
    final idx = assignments.indexWhere((a) => a.id == updated.id);
    if (idx != -1) {
      assignments[idx] = updated;
      notifyListeners();
    }
  }

  void deleteAssignment(String id) {
    assignments.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  /// Retourne les devoirs d'un cours
  List<Assignment> getCourseAssignments(String courseId) {
    return assignments.where((a) => a.courseId == courseId).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GESTION DES EMPLOIS DU TEMPS
  // ═══════════════════════════════════════════════════════════════════════════

  void addSchedule(Schedule s) {
    s.id = _nextScheduleId();
    schedules.add(s);
    notifyListeners();
  }

  void updateSchedule(Schedule updated) {
    final idx = schedules.indexWhere((s) => s.id == updated.id);
    if (idx != -1) {
      schedules[idx] = updated;
      notifyListeners();
    }
  }

  void deleteSchedule(String id) {
    schedules.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  /// Retourne l'emploi du temps d'un enseignant
  List<Schedule> getTeacherSchedule(String teacherId) {
    return schedules.where((s) => s.teacherId == teacherId).toList();
  }

  /// Retourne l'emploi du temps pour une promotion et un département
  List<Schedule> getClassSchedule(String department, String promotion) {
    final coursesForClass = courses
        .where((c) => c.department == department && c.promotion == promotion)
        .map((c) => c.id)
        .toSet();
    return schedules
        .where((s) => coursesForClass.contains(s.courseId))
        .toList();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STATISTIQUES
  // ═══════════════════════════════════════════════════════════════════════════

  int get totalStudents => students.where((s) => s.isActive).length;
  int get totalTeachers => teachers.where((t) => t.isActive).length;
  int get totalCourses => courses.length;

  /// Taux de paiement global
  double get paymentRate {
    if (payments.isEmpty) return 0;
    final paid = payments.where((p) => p.status == 'paid').length;
    return paid / payments.length * 100;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DONNÉES DE DÉMONSTRATION
  // ═══════════════════════════════════════════════════════════════════════════

  void _seedData() {
    // Enseignants
    final t1 = Teacher(
      id: '',
      firstName: 'Jean-Pierre',
      lastName: 'Nkurunziza',
      email: 'jp.nkurunziza@biu.bi',
      phone: '+257 79 123 456',
      department: 'Informatique',
      specialization: 'Génie Logiciel',
      grade: 'Prof.',
      contractHours: 120,
      hireDate: DateTime(2015, 9, 1),
    );
    final t2 = Teacher(
      id: '',
      firstName: 'Marie-Claire',
      lastName: 'Hakizimana',
      email: 'mc.hakizimana@biu.bi',
      phone: '+257 79 234 567',
      department: 'Gestion',
      specialization: 'Finance',
      grade: 'Dr.',
      contractHours: 100,
      hireDate: DateTime(2018, 2, 1),
    );
    final t3 = Teacher(
      id: '',
      firstName: 'Emmanuel',
      lastName: 'Bizimana',
      email: 'e.bizimana@biu.bi',
      phone: '+257 79 345 678',
      department: 'Informatique',
      specialization: 'Réseaux',
      grade: 'M.',
      contractHours: 80,
      hireDate: DateTime(2020, 9, 1),
    );
    addTeacher(t1);
    addTeacher(t2);
    addTeacher(t3);

    // Étudiants
    final students0 = [
      Student(
          id: '',
          firstName: 'Alexis',
          lastName: 'Ndayishimiye',
          email: 'alexis.n@etud.bui.bi',
          phone: '+257 71 111 001',
          department: 'Informatique',
          promotion: 'L2',
          enrollmentDate: DateTime(2023, 9, 1)),
      Student(
          id: '',
          firstName: 'Diane',
          lastName: 'Uwimana',
          email: 'diane.u@etud.bui.bi',
          phone: '+257 71 111 002',
          department: 'Informatique',
          promotion: 'L2',
          enrollmentDate: DateTime(2023, 9, 1)),
      Student(
          id: '',
          firstName: 'Patrick',
          lastName: 'Niyonkuru',
          email: 'patrick.n@etud.bui.bi',
          phone: '+257 71 111 003',
          department: 'Gestion',
          promotion: 'L1',
          enrollmentDate: DateTime(2024, 9, 1)),
      Student(
          id: '',
          firstName: 'Sandrine',
          lastName: 'Irakoze',
          email: 'sandrine.i@etud.bui.bi',
          phone: '+257 71 111 004',
          department: 'Gestion',
          promotion: 'L1',
          enrollmentDate: DateTime(2024, 9, 1)),
      Student(
          id: '',
          firstName: 'Christian',
          lastName: 'Habimana',
          email: 'christian.h@etud.bui.bi',
          phone: '+257 71 111 005',
          department: 'Informatique',
          promotion: 'L3',
          enrollmentDate: DateTime(2022, 9, 1)),
    ];
    for (final s in students0) addStudent(s);

    // Cours
    final c1 = Course(
      id: '',
      name: 'Programmation Orientée Objet',
      code: 'INFO201',
      department: 'Informatique',
      promotion: 'L2',
      teacherId: teachers[0].id,
      totalHours: 45,
      credits: 4,
      semester: 'S1',
      description: 'Introduction aux concepts POO avec Java et Dart',
    );
    final c2 = Course(
      id: '',
      name: 'Base de Données',
      code: 'INFO202',
      department: 'Informatique',
      promotion: 'L2',
      teacherId: teachers[2].id,
      totalHours: 40,
      credits: 3,
      semester: 'S1',
      description:
          'Modélisation et gestion des bases de données relationnelles',
    );
    final c3 = Course(
      id: '',
      name: 'Comptabilité Générale',
      code: 'GEST101',
      department: 'Gestion',
      promotion: 'L1',
      teacherId: teachers[1].id,
      totalHours: 50,
      credits: 5,
      semester: 'S1',
      description: 'Principes fondamentaux de la comptabilité',
    );
    final c4 = Course(
      id: '',
      name: 'Réseaux Informatiques',
      code: 'INFO301',
      department: 'Informatique',
      promotion: 'L3',
      teacherId: teachers[2].id,
      totalHours: 45,
      credits: 4,
      semester: 'S1',
      description: 'Architecture et protocoles des réseaux modernes',
    );
    addCourse(c1);
    addCourse(c2);
    addCourse(c3);
    addCourse(c4);

    // Emplois du temps
    addSchedule(Schedule(
        id: '',
        courseId: courses[0].id,
        teacherId: teachers[0].id,
        dayOfWeek: 'Lundi',
        startTime: '08:00',
        endTime: '10:00',
        room: 'A101',
        type: 'CM'));
    addSchedule(Schedule(
        id: '',
        courseId: courses[0].id,
        teacherId: teachers[0].id,
        dayOfWeek: 'Mercredi',
        startTime: '10:00',
        endTime: '12:00',
        room: 'Lab1',
        type: 'TP'));
    addSchedule(Schedule(
        id: '',
        courseId: courses[1].id,
        teacherId: teachers[2].id,
        dayOfWeek: 'Mardi',
        startTime: '14:00',
        endTime: '16:00',
        room: 'A102',
        type: 'CM'));
    addSchedule(Schedule(
        id: '',
        courseId: courses[2].id,
        teacherId: teachers[1].id,
        dayOfWeek: 'Lundi',
        startTime: '10:00',
        endTime: '12:00',
        room: 'B201',
        type: 'CM'));
    addSchedule(Schedule(
        id: '',
        courseId: courses[3].id,
        teacherId: teachers[2].id,
        dayOfWeek: 'Jeudi',
        startTime: '08:00',
        endTime: '10:00',
        room: 'Lab2',
        type: 'TP'));

    // Paiements
    addPayment(Payment(
        id: '',
        studentId: students[0].id,
        amount: 450000,
        totalDue: 450000,
        paymentDate: DateTime(2024, 9, 15),
        status: 'paid',
        academicYear: '2024-2025',
        description: 'Frais annuels'));
    addPayment(Payment(
        id: '',
        studentId: students[1].id,
        amount: 250000,
        totalDue: 450000,
        paymentDate: DateTime(2024, 9, 15),
        status: 'partial',
        academicYear: '2024-2025',
        description: 'Acompte'));
    addPayment(Payment(
        id: '',
        studentId: students[2].id,
        amount: 0,
        totalDue: 400000,
        paymentDate: DateTime(2024, 9, 1),
        status: 'unpaid',
        academicYear: '2024-2025',
        description: ''));
    addPayment(Payment(
        id: '',
        studentId: students[3].id,
        amount: 400000,
        totalDue: 400000,
        paymentDate: DateTime(2024, 10, 1),
        status: 'paid',
        academicYear: '2024-2025',
        description: 'Frais annuels'));

    // Notes
    addGrade(Grade(
        id: '',
        studentId: students[0].id,
        courseId: courses[0].id,
        continuousAssessment: 14.5,
        examGrade: 15.0,
        academicYear: '2024-2025',
        semester: 'S1'));
    addGrade(Grade(
        id: '',
        studentId: students[0].id,
        courseId: courses[1].id,
        continuousAssessment: 12.0,
        examGrade: 13.5,
        academicYear: '2024-2025',
        semester: 'S1'));
    addGrade(Grade(
        id: '',
        studentId: students[1].id,
        courseId: courses[0].id,
        continuousAssessment: 11.0,
        examGrade: 9.5,
        academicYear: '2024-2025',
        semester: 'S1'));
    addGrade(Grade(
        id: '',
        studentId: students[4].id,
        courseId: courses[3].id,
        continuousAssessment: 16.0,
        examGrade: 17.0,
        academicYear: '2024-2025',
        semester: 'S1'));

    // Présences
    final now = DateTime.now();
    // Étudiant 0 : 2 absences injustifiées (éligible)
    addAttendance(Attendance(
        id: '',
        studentId: students[0].id,
        courseId: courses[0].id,
        date: now.subtract(const Duration(days: 14)),
        isPresent: false,
        isJustified: false));
    addAttendance(Attendance(
        id: '',
        studentId: students[0].id,
        courseId: courses[0].id,
        date: now.subtract(const Duration(days: 7)),
        isPresent: false,
        isJustified: false));
    addAttendance(Attendance(
        id: '',
        studentId: students[0].id,
        courseId: courses[0].id,
        date: now.subtract(const Duration(days: 1)),
        isPresent: true,
        isJustified: false));
    // Étudiant 1 : 4 absences injustifiées (INÉLIGIBLE)
    for (int i = 1; i <= 4; i++) {
      addAttendance(Attendance(
          id: '',
          studentId: students[1].id,
          courseId: courses[0].id,
          date: now.subtract(Duration(days: i * 7)),
          isPresent: false,
          isJustified: false));
    }

    // Séances d'enseignement
    addTeachingSession(TeachingSession(
        id: '',
        courseId: courses[0].id,
        teacherId: teachers[0].id,
        sessionDate: now.subtract(const Duration(days: 14)),
        hoursCompleted: 2,
        topic: 'Introduction aux classes et objets'));
    addTeachingSession(TeachingSession(
        id: '',
        courseId: courses[0].id,
        teacherId: teachers[0].id,
        sessionDate: now.subtract(const Duration(days: 7)),
        hoursCompleted: 2,
        topic: 'Héritage et polymorphisme'));
    addTeachingSession(TeachingSession(
        id: '',
        courseId: courses[0].id,
        teacherId: teachers[0].id,
        sessionDate: now.subtract(const Duration(days: 3)),
        hoursCompleted: 2,
        topic: 'Interfaces et classes abstraites'));
    addTeachingSession(TeachingSession(
        id: '',
        courseId: courses[2].id,
        teacherId: teachers[1].id,
        sessionDate: now.subtract(const Duration(days: 10)),
        hoursCompleted: 3,
        topic: 'Plan comptable et conventions'));

    // Syllabus
    addSyllabusItem(SyllabusItem(
        id: '',
        courseId: courses[0].id,
        weekNumber: 1,
        topic: 'Introduction à la POO',
        isCompleted: true,
        description: 'Paradigme orienté objet, classes et instances',
        resources: ['Booch, G. (2007). Object-Oriented Analysis and Design']));
    addSyllabusItem(SyllabusItem(
        id: '',
        courseId: courses[0].id,
        weekNumber: 2,
        topic: 'Encapsulation et abstraction',
        isCompleted: true,
        description: 'Visibilité, getters/setters, classes abstraites',
        resources: []));
    addSyllabusItem(SyllabusItem(
        id: '',
        courseId: courses[0].id,
        weekNumber: 3,
        topic: 'Héritage',
        isCompleted: true,
        description: 'Héritage simple, surcharge, super',
        resources: []));
    addSyllabusItem(SyllabusItem(
        id: '',
        courseId: courses[0].id,
        weekNumber: 4,
        topic: 'Polymorphisme',
        isCompleted: false,
        description: 'Polymorphisme d\'inclusion, paramétrique',
        resources: []));
    addSyllabusItem(SyllabusItem(
        id: '',
        courseId: courses[0].id,
        weekNumber: 5,
        topic: 'Interfaces',
        isCompleted: false,
        description: 'Contrats, interfaces, mixins',
        resources: []));

    // Devoirs et examens
    addAssignment(Assignment(
        id: '',
        courseId: courses[0].id,
        title: 'TP1 – Modélisation d\'un système bancaire',
        type: AssignmentType.tp,
        dueDate: now.add(const Duration(days: 7)),
        totalPoints: 20,
        instructions:
            'Implémenter les classes Compte, Client, Transaction avec héritage',
        isPublished: true));
    addAssignment(Assignment(
        id: '',
        courseId: courses[0].id,
        title: 'Examen de mi-semestre',
        type: AssignmentType.exam,
        dueDate: now.add(const Duration(days: 21)),
        totalPoints: 20,
        instructions:
            'Examen sur chapitres 1-4, durée 2h, documents non autorisés',
        isPublished: true));
    addAssignment(Assignment(
        id: '',
        courseId: courses[1].id,
        title: 'TP – Conception de BDD E-commerce',
        type: AssignmentType.tp,
        dueDate: now.add(const Duration(days: 14)),
        totalPoints: 20,
        instructions:
            'Modèle entité-association, MLD et script SQL de création',
        isPublished: true));
  }
}
