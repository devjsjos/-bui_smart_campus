import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/app_data.dart';
import '../../models/teacher.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../widgets/common.dart';
import '../../utils/theme_provider.dart';
import '../login_screen.dart';
import '../admin/syllabus/syllabus_screen.dart';
import '../admin/assignments/assignments_screen.dart';
import '../admin/attendance/attendance_screen.dart';

/// Interface principale de l'enseignant.
class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  int _tab = 0;
  // Dans la démo, l'enseignant connecté est le premier de la liste
  String get _teacherId => context.read<AppData>().teachers.isNotEmpty
      ? context.read<AppData>().teachers.first.id
      : '';

  @override
  Widget build(BuildContext context) {
    final screens = [
      _TeacherDashboard(teacherId: _teacherId),
      _TeacherSchedule(teacherId: _teacherId),
      _TeacherCourses(teacherId: _teacherId),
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
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Tableau de bord'),
            BottomNavigationBarItem(
                icon: Icon(Icons.schedule_outlined),
                activeIcon: Icon(Icons.schedule),
                label: 'Emploi du temps'),
            BottomNavigationBarItem(
                icon: Icon(Icons.book_outlined),
                activeIcon: Icon(Icons.book),
                label: 'Mes cours'),
          ],
        ),
      ),
    );
  }
}

// ─── Tableau de bord enseignant ──────────────────────────────────────────────
class _TeacherDashboard extends StatelessWidget {
  final String teacherId;
  const _TeacherDashboard({required this.teacherId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final themeProv = context.watch<ThemeProvider>();
    Teacher? teacher;
    try {
      teacher = data.teachers.firstWhere((t) => t.id == teacherId);
    } catch (_) {}

    final myCourses =
        data.courses.where((c) => c.teacherId == teacherId).toList();
    double totalCompleted = 0;
    double totalContract = 0;
    for (final c in myCourses) {
      totalCompleted += data.getCompletedHours(teacherId, c.id);
      totalContract += c.totalHours;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon espace'),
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
          // Carte enseignant
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [BuiTheme.goldDeep, BuiTheme.goldMid],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    teacher != null
                        ? '${teacher.firstName[0]}${teacher.lastName[0]}'
                        : 'EN',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teacher?.displayName ?? 'Enseignant',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      Text(teacher?.department ?? '',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stats rapides
          const SectionHeader(title: 'Ma progression'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              children: [
                StatCard(
                    label: 'Cours assignés',
                    value: '${myCourses.length}',
                    icon: Icons.book_outlined,
                    color: BuiTheme.navyMid),
                StatCard(
                    label: 'Heures réalisées',
                    value: '${totalCompleted.toStringAsFixed(0)}h',
                    icon: Icons.check_circle_outline,
                    color: BuiTheme.success),
                StatCard(
                    label: 'Heures restantes',
                    value:
                        '${(totalContract - totalCompleted).clamp(0, totalContract).toStringAsFixed(0)}h',
                    icon: Icons.hourglass_bottom_outlined,
                    color: BuiTheme.warning),
                StatCard(
                    label: 'Séances enregistrées',
                    value:
                        '${data.teachingSessions.where((ts) => ts.teacherId == teacherId).length}',
                    icon: Icons.today_outlined,
                    color: BuiTheme.info),
              ],
            ),
          ),

          // Mes cours
          const SectionHeader(title: 'Mes cours'),
          ...myCourses.map((c) {
            final completed = data.getCompletedHours(teacherId, c.id);
            final remaining = data.getRemainingHours(teacherId, c.id);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(c.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontSize: 14))),
                        StatusBadge(label: c.code, color: BuiTheme.navyMid),
                      ],
                    ),
                    const SizedBox(height: 10),
                    HourProgressBar(
                      completed: completed,
                      total: c.totalHours.toDouble(),
                      label: 'Heures réalisées',
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.add, size: 14),
                          label: const Text('Séance',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () =>
                              _showSessionForm(context, c.id, teacherId),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.list_alt_outlined, size: 14),
                          label: const Text('Syllabus',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      SyllabusScreen(courseId: c.id))),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showSessionForm(
      BuildContext context, String courseId, String teacherId) {
    final topicCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    double hours = 2;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Enregistrer une séance',
                    style: Theme.of(ctx).textTheme.headlineMedium),
                const SizedBox(height: 16),
                TextFormField(
                  controller: topicCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Sujet de la séance'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 12),
                Row(children: [
                  const Text('Durée : '),
                  DropdownButton<double>(
                    value: hours,
                    items: [1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0]
                        .map((h) =>
                            DropdownMenuItem(value: h, child: Text('${h}h')))
                        .toList(),
                    onChanged: (v) => setS(() => hours = v!),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Observations (facultatif)'),
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (topicCtrl.text.trim().isEmpty) return;
                      context
                          .read<AppData>()
                          .addTeachingSession(TeachingSession(
                            id: '',
                            courseId: courseId,
                            teacherId: teacherId,
                            sessionDate: DateTime.now(),
                            hoursCompleted: hours,
                            topic: topicCtrl.text.trim(),
                            notes: notesCtrl.text.trim(),
                          ));
                      Navigator.pop(ctx);
                      showSnack(context, 'Séance enregistrée');
                    },
                    child: const Text('Enregistrer'),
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

// ─── Emploi du temps de l'enseignant ─────────────────────────────────────────
class _TeacherSchedule extends StatefulWidget {
  final String teacherId;
  const _TeacherSchedule({required this.teacherId});

  @override
  State<_TeacherSchedule> createState() => _TeacherScheduleState();
}

class _TeacherScheduleState extends State<_TeacherSchedule> {
  final _days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  String _day = 'Lundi';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final schedule = data
        .getTeacherSchedule(widget.teacherId)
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
            child: schedule.isEmpty
                ? Center(
                    child: Text('Aucun cours ce jour',
                        style: Theme.of(context).textTheme.bodyMedium))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: schedule.length,
                    itemBuilder: (ctx, i) {
                      final s = schedule[i];
                      String courseName = '–';
                      try {
                        courseName = data.courses
                            .firstWhere((c) => c.id == s.courseId)
                            .name;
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
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    StatusBadge(
                                        label: s.room, color: BuiTheme.info),
                                    const SizedBox(width: 6),
                                    StatusBadge(
                                        label: s.type,
                                        color: BuiTheme.goldDeep),
                                  ]),
                                ]),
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

// ─── Liste cours de l'enseignant ──────────────────────────────────────────────
class _TeacherCourses extends StatelessWidget {
  final String teacherId;
  const _TeacherCourses({required this.teacherId});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final courses =
        data.courses.where((c) => c.teacherId == teacherId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes cours')),
      body: courses.isEmpty
          ? Center(
              child: Text('Aucun cours assigné',
                  style: Theme.of(context).textTheme.bodyMedium))
          : ListView.builder(
              itemCount: courses.length,
              itemBuilder: (ctx, i) {
                final c = courses[i];
                return Card(
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: BuiTheme.info.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.book_outlined,
                          color: BuiTheme.info, size: 20),
                    ),
                    title: Text(c.name),
                    subtitle:
                        Text('${c.code} · ${c.promotion} · ${c.semester}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: const Icon(Icons.list_alt_outlined, size: 20),
                          tooltip: 'Syllabus',
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      SyllabusScreen(courseId: c.id)))),
                      IconButton(
                          icon: const Icon(Icons.assignment_outlined, size: 20),
                          tooltip: 'Devoirs',
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      AssignmentsScreen(courseId: c.id)))),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}
