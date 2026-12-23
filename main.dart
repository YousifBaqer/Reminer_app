// import = bring in ready-made tools
import 'dart:async'; // gives us Timer

import 'package:flutter/material.dart'; // gives us widgets

// main = where the app starts
void main() {
  runApp(
    MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ReminderPage(),
    ),
  );
}

// class = a plan. This one describes a single reminder.
class Reminder {
  String title;
  DateTime when;
  bool done = false;
  bool alerted = false;
  Reminder(this.title, this.when);
}

// StatefulWidget = a screen that can change
class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});
  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  final List<Reminder> reminders = []; // all reminders
  final input = TextEditingController(); // reads the text box
  Timer? timer;

  // runs once when the screen opens
  @override
  void initState() {
    super.initState();
    // check the clock every second
    timer = Timer.periodic(const Duration(seconds: 1), (_) => checkTime());
  }

  // runs when the screen closes: clean up
  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void checkTime() {
    for (final r in reminders) {
      if (!r.done && !r.alerted && DateTime.now().isAfter(r.when)) {
        r.alerted = true;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Reminder: ${r.title}')));
      }
    }
  }

  // Future + await = wait for the user to choose
  Future<void> addReminder() async {
    final text = input.text.trim();
    if (text.isEmpty) return; // no text, do nothing

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return; // cancelled

    final now = DateTime.now();
    var when = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    // a time that already passed means tomorrow
    if (when.isBefore(
      DateTime(now.year, now.month, now.day, now.hour, now.minute),
    )) {
      when = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
    }

    // setState = change the data AND redraw the screen
    setState(() {
      reminders.add(Reminder(text, when));
      input.clear();
    });
  }

  // build = draws the screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Reminders')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: input,
              decoration: const InputDecoration(
                labelText: 'Remind me to...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => addReminder(),
            ),
          ),
          Expanded(
            child: reminders.isEmpty
                ? const Center(child: Text('Type a task, then press +'))
                : ListView.builder(
                    itemCount: reminders.length,
                    itemBuilder: (context, i) {
                      final r = reminders[i];
                      return ListTile(
                        leading: Checkbox(
                          value: r.done,
                          onChanged: (v) => setState(() => r.done = v!),
                        ),
                        title: Text(r.title),
                        subtitle: Text(
                          TimeOfDay.fromDateTime(r.when).format(context),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              setState(() => reminders.removeAt(i)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addReminder,
        child: const Icon(Icons.add),
      ),
    );
  }
}
