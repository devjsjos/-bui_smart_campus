import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/app_data.dart';
import '../../models/student.dart';
import '../../utils/theme.dart';
import '../../widgets/common.dart';
import '../../utils/theme_provider.dart';
import '../login_screen.dart';

/// Interface principale de l'étudiant.
class StudentHome extends StatefulWidget {
  final String studentId;
  const StudentHome({super.key, required this.studentId});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      _StudentProfile(studentId: widget.studentId),
      _StudentSchedule(studentId: widget.studentId),
      _StudentGrades(studentId: widget.studentId),
      _StudentAttendanceSummary(studentId: widget.studentId),
    ];

    return Scaffold(
      body: screens[_tab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
            border: Border(top: BorderSide(color: BuiTheme.lineGray))),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil'),
            BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_outlined),
                activeIcon: Icon(Icons.calendar_month),
                label: 'Emploi du temps'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_outlined),
                activeIcon: Icon(Icons.bar_chart),
                label: 'Notes'),
            BottomNavigationBarItem(
                icon: Icon(Icons.checklist_outlined),
                activeIcon: Icon(Icons.checklist),
                label: 'Présences'),
          ],
        ),
      ),
    );
  }
}

// ─── Profil étudiant ─────────────────────────────────────────────────────────
class _StudentProfile extends StatelessWidget {
  final String studentId;
  const _StudentProfile({required this.studentId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final themeProv = context.watch<ThemeProvider>();
    final student = data.students.firstWhere((s) => s.id == studentId);
    final payment = data.getStudentPayment(studentId, '2024-2025');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          IconButton(
            icon: Icon(themeProv.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => themeProv.toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ],
      ),
      body: ListView(
        children: [
          ProfileHeader(
            name: student.fullName,
            subtitle: 'Matricule : ${student.matricule}',
            initials: '${student.firstName[0]}${student.lastName[0]}',
            avatarColor: BuiTheme.navyLight,
            chips: [
              StatusBadge(
                  label: student.promotion,
                  color: BuiTheme.goldMid,
                  textColor: Colors.white),
            ],
          ),

          const SectionHeader(title: 'Informations personnelles'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                InfoRow(
                    label: 'Email',
                    value: student.email,
                    icon: Icons.alternate_email),
                InfoRow(
                    label: 'Téléphone',
                    value: student.phone,
                    icon: Icons.phone_outlined),
                InfoRow(
                    label: 'Département',
                    value: student.department,
                    icon: Icons.business_outlined),
                InfoRow(
                    label: 'Promotion',
                    value: student.promotion,
                    icon: Icons.grade_outlined),
                InfoRow(
                    label: 'Date d\'inscription',
                    value:
                        '${student.enrollmentDate.day}/${student.enrollmentDate.month}/${student.enrollmentDate.year}',
                    icon: Icons.calendar_today_outlined),
              ]),
            ),
          ),

          const SectionHeader(title: 'Situation financière 2024–2025'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: payment == null
                  ? const Text('Aucune information de paiement')
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Statut du paiement'),
                            StatusBadge(
                              label: payment.status == 'paid'
                                  ? 'Payé'
                                  : payment.status == 'partial'
                                      ? 'Partiel'
                                      : 'Impayé',
                              color: payment.status == 'paid'
                                  ? BuiTheme.success
                                  : payment.status == 'partial'
                                      ? BuiTheme.warning
                                      : BuiTheme.danger,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        InfoRow(
                            label: 'Montant dû',
                            value: '${_fmt(payment.totalDue)} BIF'),
                        InfoRow(
                            label: 'Montant payé',
                            value: '${_fmt(payment.amount)} BIF'),
                        if (payment.remainingAmount > 0)
                          InfoRow(
                              label: 'Reste à payer',
                              value: '${_fmt(payment.remainingAmount)} BIF'),
                      ],
                    ),
            ),
          ),

          // Export relevé de notes
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.download_outlined),
              label: const Text('Exporter le relevé de notes (simulé)'),
              onPressed: () => _exportTranscript(context, student, data),
            ),
          ),
        ],
      ),
    );
  }

  void _exportTranscript(BuildContext context, student, AppData data) {
    // Simule l'export d'un relevé de notes (sans dépendance PDF externe)
    final grades = data.getStudentGrades(student.id);
    final content = StringBuffer();
    content.writeln('=== RELEVÉ DE NOTES BIU ===');
    content.writeln('Étudiant : ${student.fullName}');
    content.writeln('Matricule : ${student.matricule}');
    content.writeln('Département : ${student.department}');
    content.writeln('Promotion : ${student.promotion}');
    content.writeln('Année : 2024–2025');
    content.writeln('');
    for (final g in grades) {
      String courseName = 'Cours';
      try {
        courseName = data.courses.firstWhere((c) => c.id == g.courseId).name;
      } catch (_) {}
      content.writeln(
          '$courseName : CC=${g.continuousAssessment?.toStringAsFixed(1) ?? '-'} '
          'Exam=${g.examGrade?.toStringAsFixed(1) ?? '-'} '
          'Moy=${g.average?.toStringAsFixed(2) ?? '-'} (${g.mention})');
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.description_outlined, color: BuiTheme.navyDeep),
          const SizedBox(width: 8),
          const Text('Relevé de notes'),
        ]),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: BuiTheme.parchment,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: BuiTheme.lineGray),
                ),
                child: Text(content.toString(),
                    style:
                        const TextStyle(fontFamily: 'monospace', fontSize: 12)),
              ),
              const SizedBox(height: 8),
              Text(
                  '* Dans l\'application finale, ce relevé serait exporté en PDF.',
                  style: TextStyle(
                      fontSize: 11,
                      color: BuiTheme.dustGray,
                      fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ─── Emploi du temps étudiant ─────────────────────────────────────────────────
class _StudentSchedule extends StatefulWidget {
  final String studentId;
  const _StudentSchedule({required this.studentId});

  @override
  State<_StudentSchedule> createState() => _StudentScheduleState();
}

class _StudentScheduleState extends State<_StudentSchedule> {
  final _days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  String _day = 'Lundi';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final student = data.students.firstWhere((s) => s.id == widget.studentId);
    final schedules = data
        .getClassSchedule(student.department, student.promotion)
        .where((s) => s.dayOfWeek == _day)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      appBar: AppBar(title: const Text('Mon emploi du temps')),
      body: Column(
        children: [
          FilterChips(
            options: _days,
            selected: _day,
            onSelected: (v) => setState(() => _day = v),
          ),
          Expanded(
            child: schedules.isEmpty
                ? Center(
                    child: Text('Aucun cours ce jour',
                        style: Theme.of(context).textTheme.bodyMedium))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: schedules.length,
                    itemBuilder: (ctx, i) {
                      final s = schedules[i];
                      String courseName = '–';
                      String teacherName = '–';
                      try {
                        courseName = data.courses
                            .firstWhere((c) => c.id == s.courseId)
                            .name;
                      } catch (_) {}
                      try {
                        teacherName = data.teachers
                            .firstWhere((t) => t.id == s.teacherId)
                            .displayName;
                      } catch (_) {}
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Row(children: [
                          Column(children: [
                            Text(s.startTime,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: BuiTheme.navyDeep)),
                            Container(
                                width: 1,
                                height: 16,
                                color: BuiTheme.lineGray,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 3)),
                            Text(s.endTime,
                                style: TextStyle(
                                    fontSize: 12, color: BuiTheme.dustGray)),
                          ]),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(courseName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontSize: 14)),
                                const SizedBox(height: 2),
                                Text(teacherName,
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 6),
                                Row(children: [
                                  StatusBadge(
                                      label: s.room, color: BuiTheme.info),
                                  const SizedBox(width: 6),
                                  StatusBadge(
                                      label: s.type, color: BuiTheme.goldDeep),
                                ]),
                              ],
                            ),
                          ),
                        ]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Notes étudiant ───────────────────────────────────────────────────────────
class _StudentGrades extends StatelessWidget {
  final String studentId;
  const _StudentGrades({required this.studentId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final grades = data.getStudentGrades(studentId);

    // Calcul de la moyenne générale
    final averages = grades.map((g) => g.average).whereType<double>().toList();
    final generalAvg = averages.isEmpty
        ? null
        : averages.reduce((a, b) => a + b) / averages.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes résultats')),
      body: Column(
        children: [
          // Carte moyenne générale
          if (generalAvg != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: generalAvg >= 10
                      ? [BuiTheme.success, const Color(0xFF2E9E60)]
                      : [BuiTheme.danger, const Color(0xFFE05050)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Moyenne générale',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(generalAvg.toStringAsFixed(2),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700)),
                      ]),
                  Icon(generalAvg >= 10 ? Icons.emoji_events : Icons.school,
                      color: Colors.white.withValues(alpha: 0.5), size: 40),
                ],
              ),
            ),
          Expanded(
            child: grades.isEmpty
                ? Center(
                    child: Text('Aucune note disponible',
                        style: Theme.of(context).textTheme.bodyMedium))
                : ListView.builder(
                    itemCount: grades.length,
                    itemBuilder: (ctx, i) {
                      final g = grades[i];
                      String courseName = 'Cours';
                      int courseCredits = 0;
                      try {
                        final c =
                            data.courses.firstWhere((c) => c.id == g.courseId);
                        courseName = c.name;
                        courseCredits = c.credits;
                      } catch (_) {}
                      final eligible =
                          data.isExamEligible(studentId, g.courseId);
                      final absences =
                          data.countUnjustifiedAbsences(studentId, g.courseId);

                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(courseName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(
                                      'CC : ${g.continuousAssessment?.toStringAsFixed(1) ?? '-'}/20'
                                      '  |  Exam : ${g.examGrade?.toStringAsFixed(1) ?? '-'}/20',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    StatusBadge(
                                        label: g.mention,
                                        color: g.isPassed
                                            ? BuiTheme.success
                                            : BuiTheme.danger),
                                    const SizedBox(width: 6),
                                    AttendanceIndicator(
                                        absent: absences, eligible: eligible),
                                  ]),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  g.average?.toStringAsFixed(2) ?? '-',
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: g.isPassed
                                          ? BuiTheme.success
                                          : BuiTheme.danger),
                                ),
                                Text('$courseCredits crédits',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Présences étudiant ───────────────────────────────────────────────────────
class _StudentAttendanceSummary extends StatelessWidget {
  final String studentId;
  const _StudentAttendanceSummary({required this.studentId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final student = data.students.firstWhere((s) => s.id == studentId);
    final myCourses = data.courses
        .where((c) =>
            c.department == student.department &&
            c.promotion == student.promotion)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes présences')),
      body: myCourses.isEmpty
          ? Center(
              child: Text('Aucun cours trouvé',
                  style: Theme.of(context).textTheme.bodyMedium))
          : ListView(
              children: [
                const SectionHeader(
                    title: 'Éligibilité aux examens',
                    subtitle: 'Règle : max. 3 absences injustifiées par cours'),
                ...myCourses.map((c) {
                  final absences =
                      data.countUnjustifiedAbsences(studentId, c.id);
                  final eligible = data.isExamEligible(studentId, c.id);
                  final allAttendances =
                      data.getStudentCourseAttendances(studentId, c.id);
                  final present =
                      allAttendances.where((a) => a.isPresent).length;
                  final justified = allAttendances
                      .where((a) => !a.isPresent && a.isJustified)
                      .length;

                  return Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: eligible
                              ? BuiTheme.success.withValues(alpha: 0.3)
                              : BuiTheme.danger.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontSize: 14)),
                        const SizedBox(height: 8),
                        Row(children: [
                          _AttStat('Présences', present, BuiTheme.success),
                          const SizedBox(width: 12),
                          _AttStat('Justifiées', justified, BuiTheme.warning),
                          const SizedBox(width: 12),
                          _AttStat('Injustifiées', absences, BuiTheme.danger),
                        ]),
                        const SizedBox(height: 10),
                        AttendanceIndicator(
                            absent: absences, eligible: eligible),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _AttStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _AttStat(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text('$count',
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}
