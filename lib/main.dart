import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task.dart';

late Box taskBox;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  taskBox = await Hive.openBox('tasks');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily To-Do',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? taskValue;
  @override
  Widget build(BuildContext context) {
    double deviceHeight = MediaQuery.of(context).size.height;
    double deviceWidth = MediaQuery.of(context).size.width;

    Widget tasksWidget() {
      return ValueListenableBuilder(
        valueListenable: taskBox.listenable(),
        builder: (context, box, widget) {
          if (box.isEmpty) {
            return const Center(
              child: Text('No tasks yet. Add a task!'),
            );
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              Map task = box.getAt(index);

              return ListTile(
                leading: Checkbox(
                  value: task['done'],
                  onChanged: (value) {
                    task['done'] = value;
                    taskBox.putAt(index, task);
                  },
                ),
                title: Text(
                  task['task'],
                  style: TextStyle(
                    decoration: task['done']
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                subtitle: Text(
                  task['timestamp'].toString(),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    taskBox.deleteAt(index);
                  },
                ),
              );
              },
          );
        },
      );
    }

return Scaffold(
appBar: AppBar(
title: const Text('Daily To-Do'),
),
body: SizedBox(
height: deviceHeight,
width: deviceWidth,
child: tasksWidget(),
),
floatingActionButton: FloatingActionButton(
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add a New Task'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter your task...',
            ),
            onChanged: (value) {
              taskValue = value;
            },
            onSubmitted: (value) async {
              if (value.trim().isNotEmpty) {
                Task newTask = Task(
                  task: value.trim(),
                  timestamp: DateTime.now(),
                  done: false,
                );

                await taskBox.add(newTask.toMap());
              }

              if (!context.mounted) return;

              Navigator.pop(context);
            },
          ),
        );
      },
    );
  },
child: const Icon(Icons.add),
),
);
  }
}