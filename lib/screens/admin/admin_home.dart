import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/app_data.dart';

import '../../utils/theme.dart';
import '../../utils/theme_provider.dart';
import '../../widgets/common.dart';
import '../login_screen.dart';
import 'students/students_list_screen.dart';
import 'teachers/teachers_list_screen.dart';
import 'courses/courses_list_screen.dart';
import 'payments/payments_screen.dart';
import 'schedules/schedules_screen.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    AdminDashboard(),
    StudentsListScreen(),
    TeachersListScreen(),
    CoursesListScreen(),
    PaymentsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: BuiTheme.lineGray, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Tableau de bord'),
            BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                activeIcon: Icon(Icons.people),
                label: 'Étudiants'),
            BottomNavigationBarItem(
                icon: Icon(Icons.school_outlined),
                activeIcon: Icon(Icons.school),
                label: 'Enseignants'),
            BottomNavigationBarItem(
                icon: Icon(Icons.book_outlined),
                activeIcon: Icon(Icons.book),
                label: 'Cours'),
            BottomNavigationBarItem(
                icon: Icon(Icons.payment_outlined),
                activeIcon: Icon(Icons.payment),
                label: 'Paiements'),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final themeProv = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('BIU Smart Campus'),
        actions: [
          IconButton(
            icon: Icon(themeProv.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => themeProv.toggle(),
            tooltip: 'Basculer le thème',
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
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [BuiTheme.navyDeep, BuiTheme.navyMid],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: BuiTheme.goldMid.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4)),
                  child: const Text('ADMIN',
                      style: TextStyle(
                          color: BuiTheme.goldLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1)),
                ),
                const SizedBox(height: 10),
                const Text('Bienvenue,\nAdministrateur',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2)),
                const SizedBox(height: 6),
                Text('Année académique 2024–2025 · Semestre 1',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12)),
              ],
            ),
          ),
          const SectionHeader(
              title: 'Vue d\'ensemble', subtitle: 'Données en temps réel'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.3,
              children: [
                StatCard(
                    label: 'Étudiants actifs',
                    value: '${data.totalStudents}',
                    icon: Icons.people_outline,
                    color: BuiTheme.navyMid),
                StatCard(
                    label: 'Enseignants',
                    value: '${data.totalTeachers}',
                    icon: Icons.school_outlined,
                    color: BuiTheme.goldDeep),
                StatCard(
                    label: 'Cours actifs',
                    value: '${data.totalCourses}',
                    icon: Icons.book_outlined,
                    color: BuiTheme.info),
                StatCard(
                    label: 'Taux de paiement',
                    value: '${data.paymentRate.toStringAsFixed(0)}%',
                    icon: Icons.show_chart,
                    color: BuiTheme.success),
              ],
            ),
          ),
          const SectionHeader(title: 'Gestion rapide'),
          _QuickActionTile(
            icon: Icons.calendar_month_outlined,
            label: 'Gérer les emplois du temps',
            subtitle: '${data.schedules.length} créneaux planifiés',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SchedulesScreen())),
          ),
          _QuickActionTile(
            icon: Icons.bar_chart_outlined,
            label: 'Statistiques détaillées',
            subtitle: 'Rapports et analyses',
            onTap: () => _showStatsDialog(context, data),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showStatsDialog(BuildContext context, AppData data) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: BuiTheme.navyDeep.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.bar_chart, color: BuiTheme.navyDeep)),
          const SizedBox(width: 10),
          const Text('Statistiques BUI'),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _StatLine('Étudiants actifs', '${data.totalStudents}'),
          _StatLine('Enseignants actifs', '${data.totalTeachers}'),
          _StatLine('Cours dispensés', '${data.totalCourses}'),
          _StatLine(
              'Taux de paiement', '${data.paymentRate.toStringAsFixed(1)}%'),
          _StatLine('Créneaux horaires', '${data.schedules.length}'),
          _StatLine('Notes enregistrées', '${data.grades.length}'),
        ]),
        actions: [
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fermer'))
        ],
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  const _StatLine(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]));
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final VoidCallback onTap;
  const _QuickActionTile(
      {required this.icon,
      required this.label,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? BuiTheme.darkCard : BuiTheme.paperWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isDark ? BuiTheme.darkBorder : BuiTheme.lineGray),
        ),
        child: Row(children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: BuiTheme.navyDeep.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: BuiTheme.navyDeep, size: 20)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontSize: 14)),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ])),
          Icon(Icons.chevron_right, color: BuiTheme.dustGray, size: 20),
        ]),
      ),
    );
  }
}
