import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notifications.dart';
import 'task.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications();
  runApp(MaterialApp(
    title: 'Remind Me',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF7C5CFF),
      brightness: Brightness.dark,
    ),
    home: const Home(),
  ));
}

const tabs = ['Today', 'Tomorrow', 'Upcoming', 'Pending', 'Done'];

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('tasks');
    if (raw != null) {
      tasks = (jsonDecode(raw) as List).map((e) => Task.fromJson(e)).toList();
    }
    if (mounted) setState(() {});
    await reschedule(tasks);
  }

  Future<void> _save() async {
    setState(() {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(tasks.map((t) => t.toJson()).toList()));
    await reschedule(tasks);
  }

  List<Task> _filter(String tab) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final after = DateTime(now.year, now.month, now.day + 2);
    final list = tasks.where((t) {
      if (tab == 'Done') return t.done;
      if (t.done) return false;
      return switch (tab) {
        'Pending' => t.due.isBefore(now),
        'Today' => !t.due.isBefore(now) && t.due.isBefore(tomorrow),
        'Tomorrow' => !t.due.isBefore(tomorrow) && t.due.isBefore(after),
        _ => !t.due.isBefore(after),
      };
    }).toList();
    return list..sort((a, b) => a.due.compareTo(b.due));
  }

  Future<void> _edit([Task? task]) async {
    var title = task?.title ?? '';
    var due = task?.due ?? DateTime.now().add(const Duration(hours: 1));

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(task == null ? 'Naya kaam' : 'Kaam badlo'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              initialValue: title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Kya karna hai?'),
              onChanged: (v) => title = v,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text(_format(due)),
              onPressed: () async {
                final now = DateTime.now();
                final date = await showDatePicker(
                  context: context,
                  initialDate: due.isBefore(now) ? now : due,
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: DateTime(now.year + 5),
                );
                if (date == null || !context.mounted) return;
                final time = await showTimePicker(
                    context: context, initialTime: TimeOfDay.fromDateTime(due));
                if (time == null) return;
                setLocal(() => due = DateTime(
                    date.year, date.month, date.day, time.hour, time.minute));
              },
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true || title.trim().isEmpty) return;
    if (task == null) {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      tasks.add(Task(id: id, title: title.trim(), due: due));
    } else {
      task.title = title.trim();
      task.due = due;
    }
    await _save();
  }

  String _format(DateTime d) {
    final l = MaterialLocalizations.of(context);
    return '${l.formatMediumDate(d)}, ${l.formatTimeOfDay(TimeOfDay.fromDateTime(d))}';
  }

  Widget _list(String tab) {
    final list = _filter(tab);
    if (list.isEmpty) {
      return const Center(child: Text('Yahan koi kaam nahi.\n+ dabakar naya jodo.', textAlign: TextAlign.center));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final t = list[i];
        return Dismissible(
          key: ValueKey('$tab-${t.id}'),
          background: const Align(alignment: Alignment.centerLeft, child: Icon(Icons.delete)),
          onDismissed: (_) {
            tasks.remove(t);
            _save();
          },
          child: Card(
            child: ListTile(
              leading: Checkbox(
                value: t.done,
                onChanged: (v) {
                  t.done = v ?? false;
                  _save();
                },
              ),
              title: Text(t.title,
                  style: TextStyle(decoration: t.done ? TextDecoration.lineThrough : null)),
              subtitle: Text(_format(t.due),
                  style: TextStyle(color: tab == 'Pending' ? Colors.orangeAccent : null)),
              onTap: () => _edit(t),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Remind Me'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final t in tabs) Tab(text: '$t (${_filter(t).length})')],
          ),
        ),
        body: TabBarView(children: [for (final t in tabs) _list(t)]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _edit,
          icon: const Icon(Icons.add),
          label: const Text('Kaam jodo'),
        ),
      ),
    );
  }
}
