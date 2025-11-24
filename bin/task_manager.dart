// bin/task_manager.dart
import 'dart:io';
import '../lib/task_manager.dart';
import '../lib/task.dart';
import '../lib/storage.dart';
import '../lib/exceptions.dart';

Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runInteractiveMenu();
}

Future<void> runInteractiveMenu() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Try loading existing tasks
  try {
    final loaded = await storage.loadTasksOrThrow();
    for (var t in loaded) manager.addTask(t);
    if (loaded.isNotEmpty) {
      print('Loaded ${loaded.length} tasks from tasks.json');
    }
  } catch (e) {
    print('Could not load tasks: $e');
  }

  var keepRunning = true;
  while (keepRunning) {
    print('\n=== Task Manager Menu ===');
    print('1. List all tasks');
    print('2. Add task');
    print('3. Edit task');
    print('4. Find tasks by title');
    print('5. Remove task');
    print('6. Save tasks to JSON');
    print('7. Load tasks from JSON');
    print('8. Show stats');
    print('9. Exit');
    stdout.write('Choose an option (1-9): ');
    final choice = stdin.readLineSync()?.trim();

    switch (choice) {
      case '1':
        _listTasks(manager);
        break;
      case '2':
        await _addTaskInteractive(manager);
        break;
      case '3':
        await _editTaskInteractive(manager);
        break;
      case '4':
        _findByTitleInteractive(manager);
        break;
      case '5':
        _removeTaskInteractive(manager);
        break;
      case '6':
        try {
          await storage.saveTasksOrThrow(manager.allTasks);
          print('Saved ${manager.allTasks.length} tasks to tasks.json');
        } catch (e) {
          print('Save failed: $e');
        }
        break;
      case '7':
        try {
          final loaded = await storage.loadTasksOrThrow();
          // Remove current tasks
          final ids = manager.allTasks.map((t) => t.id).toList();
          for (var id in ids) {
            try {
              manager.removeTaskOrThrow(id);
            } catch (_) {}
          }
          for (var t in loaded) manager.addTask(t);
          print('Loaded ${loaded.length} tasks from tasks.json');
        } catch (e) {
          print('Load failed: $e');
        }
        break;
      case '8':
        final stats = manager.getTaskStats();
        print('\n--- Task Statistics ---');
        stats.forEach((k, v) => print('$k: $v'));
        break;
      case '9':
        print('Exiting... Goodbye!');
        keepRunning = false;
        break;
      default:
        print('Invalid option, please choose 1-9.');
    }
  }
}

void _listTasks(TaskManager manager) {
  final tasks = manager.allTasks;
  if (tasks.isEmpty) {
    print('No tasks found.');
    return;
  }
  print('\n--- All Tasks ---');
  for (var t in tasks) {
    print('ID: ${t.id} | ${t}');
  }
}

Future<void> _addTaskInteractive(TaskManager manager) async {
  stdout.write('Enter id: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  if (id.isEmpty) {
    print('ID cannot be empty.');
    return;
  }
  if (manager.findTaskById(id) != null) {
    print('Task with ID $id already exists.');
    return;
  }

  stdout.write('Enter title: ');
  final title = stdin.readLineSync()?.trim() ?? '';
  if (title.isEmpty) {
    print('Title cannot be empty.');
    return;
  }

  stdout.write('Enter description (optional): ');
  final description = stdin.readLineSync();

  stdout.write('Enter due date (YYYY-MM-DD) or leave blank: ');
  final dueInput = stdin.readLineSync()?.trim();
  DateTime? dueDate;
  if (dueInput != null && dueInput.isNotEmpty) {
    try {
      dueDate = DateTime.parse(dueInput);
    } catch (e) {
      print('Invalid date format. Skipping due date.');
      dueDate = null;
    }
  }

  final task = Task(
    id: id,
    title: title,
    description: description ?? '',
    dueDate: dueDate,
  );
  final ok = manager.addTask(task);
  if (ok) print('Task added: ${task.title}');
  else print('Failed to add task. ID may already exist.');
}

Future<void> _editTaskInteractive(TaskManager manager) async {
  stdout.write('Enter id of the task to edit: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  final task = manager.findTaskById(id);
  if (task == null) {
    print('Task not found.');
    return;
  }
  print('Current: ${task}');
  stdout.write('New title (leave blank to keep): ');
  final title = stdin.readLineSync();
  stdout.write('New description (leave blank to keep): ');
  final description = stdin.readLineSync();
  stdout.write('New due date (YYYY-MM-DD) or leave blank: ');
  final dueInput = stdin.readLineSync()?.trim();
  DateTime? dueDate;
  if (dueInput != null && dueInput.isNotEmpty) {
    try {
      dueDate = DateTime.parse(dueInput);
    } catch (e) {
      print('Invalid date format. Keeping previous due date.');
      dueDate = task.dueDate;
    }
  } else {
    dueDate = task.dueDate;
  }
  stdout.write('Mark completed? (y/n, leave blank to keep): ');
  final comp = stdin.readLineSync()?.trim().toLowerCase();
  bool? isCompleted;
  if (comp == 'y') isCompleted = true;
  else if (comp == 'n') isCompleted = false;

  final updated = manager.updateTask(id,
      title: (title != null && title.trim().isNotEmpty) ? title.trim() : null,
      description:
          (description != null && description.trim().isNotEmpty) ? description.trim() : null,
      dueDate: dueDate,
      isCompleted: isCompleted);
  if (updated) print('Task updated.');
  else print('Update failed.');
}

void _findByTitleInteractive(TaskManager manager) {
  stdout.write('Enter search query for title: ');
  final q = stdin.readLineSync()?.trim() ?? '';
  final results = manager.findTasksByTitle(q);
  if (results.isEmpty) {
    print('No tasks matched your query.');
    return;
  }
  print('\n--- Search Results ---');
  for (var t in results) {
    print('ID: ${t.id} | ${t}');
  }
}

void _removeTaskInteractive(TaskManager manager) {
  stdout.write('Enter id to remove: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  if (id.isEmpty) {
    print('ID cannot be empty.');
    return;
  }
  try {
    manager.removeTaskOrThrow(id);
    print('Task removed.');
  } on TaskNotFoundException catch (e) {
    print('Error: $e');
  }
}
