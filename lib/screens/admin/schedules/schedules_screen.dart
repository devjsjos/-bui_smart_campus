import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/app_data.dart';
import '../../../models/models.dart';
import '../../../utils/theme.dart';
import '../../../widgets/common.dart';

/// Gestion des emplois du temps pour l'administrateur.
class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  final _days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  String _selectedDay = 'Lundi';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final daySchedules = data.schedules
        .where((s) => s.dayOfWeek == _selectedDay)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      appBar: AppBar(title: const Text('Emplois du temps')),
      body: Column(
        children: [
          FilterChips(
            options: _days,
            selected: _selectedDay,
            onSelected: (v) => setState(() => _selectedDay = v),
          ),
          Expanded(
            child: daySchedules.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 48,
                            color: BuiTheme.dustGray.withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('Aucun créneau ce jour',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: daySchedules.length,
                    itemBuilder: (ctx, i) {
                      final s = daySchedules[i];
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
                        child: Row(
                          children: [
                            // Colonne horaire
                            Column(
                              children: [
                                Text(s.startTime,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: BuiTheme.navyDeep)),
                                Container(
                                    width: 1,
                                    height: 20,
                                    color: BuiTheme.lineGray,
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 4)),
                                Text(s.endTime,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: BuiTheme.dustGray)),
                              ],
                            ),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    StatusBadge(
                                        label: s.room, color: BuiTheme.info),
                                    const SizedBox(width: 6),
                                    StatusBadge(
                                        label: s.type,
                                        color: BuiTheme.goldDeep),
                                  ]),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert,
                                  color: BuiTheme.dustGray, size: 20),
                              onSelected: (a) async {
                                if (a == 'edit') {
                                  _showScheduleForm(context, schedule: s);
                                } else {
                                  final ok = await showDeleteDialog(
                                      context, 'ce créneau');
                                  if (ok == true && context.mounted) {
                                    data.deleteSchedule(s.id);
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(children: [
                                      Icon(Icons.edit_outlined, size: 16),
                                      SizedBox(width: 8),
                                      Text('Modifier')
                                    ])),
                                PopupMenuItem(
                                    value: 'delete',
                                    child: Row(children: [
                                      Icon(Icons.delete_outline,
                                          size: 16, color: BuiTheme.danger),
                                      const SizedBox(width: 8),
                                      Text('Supprimer',
                                          style:
                                              TextStyle(color: BuiTheme.danger))
                                    ])),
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
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_schedule',
        onPressed: () => _showScheduleForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showScheduleForm(BuildContext ctx, {Schedule? schedule}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ScheduleFormSheet(schedule: schedule),
    );
  }
}

class _ScheduleFormSheet extends StatefulWidget {
  final Schedule? schedule;
  const _ScheduleFormSheet({this.schedule});

  @override
  State<_ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<_ScheduleFormSheet> {
  final _roomCtrl = TextEditingController();
  String _day = 'Lundi';
  String _start = '08:00';
  String _end = '10:00';
  String _type = 'CM';
  String? _courseId;
  String? _teacherId;

  final _days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  final _times = [
    '07:00',
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];
  final _types = ['CM', 'TD', 'TP'];

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;
    if (s != null) {
      _day = s.dayOfWeek;
      _start = s.startTime;
      _end = s.endTime;
      _type = s.type;
      _courseId = s.courseId;
      _teacherId = s.teacherId;
      _roomCtrl.text = s.room;
    }
  }

  void _save() {
    final data = context.read<AppData>();
    if (_courseId == null || _teacherId == null) return;
    if (widget.schedule == null) {
      data.addSchedule(Schedule(
        id: '',
        courseId: _courseId!,
        teacherId: _teacherId!,
        dayOfWeek: _day,
        startTime: _start,
        endTime: _end,
        room: _roomCtrl.text.trim(),
        type: _type,
      ));
    } else {
      final s = widget.schedule!;
      s.dayOfWeek = _day;
      s.startTime = _start;
      s.endTime = _end;
      s.type = _type;
      s.room = _roomCtrl.text.trim();
      s.courseId = _courseId!;
      s.teacherId = _teacherId!;
      data.updateSchedule(s);
    }
    Navigator.pop(context);
    showSnack(context, 'Créneau enregistré');
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                widget.schedule == null
                    ? 'Nouveau créneau'
                    : 'Modifier le créneau',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _courseId ??
                  (data.courses.isNotEmpty ? data.courses.first.id : null),
              decoration: const InputDecoration(labelText: 'Cours'),
              items: data.courses
                  .map((c) => DropdownMenuItem(
                      value: c.id, child: Text('${c.code} – ${c.name}')))
                  .toList(),
              onChanged: (v) => setState(() {
                _courseId = v;
                try {
                  final c = data.courses.firstWhere((c) => c.id == v);
                  _teacherId = c.teacherId;
                } catch (_) {}
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _teacherId ??
                  (data.teachers.isNotEmpty ? data.teachers.first.id : null),
              decoration: const InputDecoration(labelText: 'Enseignant'),
              items: data.teachers
                  .map((t) =>
                      DropdownMenuItem(value: t.id, child: Text(t.displayName)))
                  .toList(),
              onChanged: (v) => setState(() => _teacherId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _day,
              decoration: const InputDecoration(labelText: 'Jour'),
              items: _days
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => _day = v!),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _start,
                  decoration: const InputDecoration(labelText: 'Début'),
                  items: _times
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _start = v!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _end,
                  decoration: const InputDecoration(labelText: 'Fin'),
                  items: _times
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _end = v!),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _roomCtrl,
                  decoration: const InputDecoration(labelText: 'Salle'),
                  textCapitalization: TextCapitalization.characters,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: _types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: _save, child: const Text('Enregistrer')),
            ),
          ],
        ),
      ),
    );
  }
}
