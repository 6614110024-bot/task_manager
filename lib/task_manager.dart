// lib/task_manager.dart
import 'task.dart';
import 'exceptions.dart';
import 'result.dart';

class TaskManager {
  final List<Task> _tasks = [];
  final Map<String, Task> _taskMap = {};
  final Set<String> _taskIds = {};

  List<Task> get allTasks => List.unmodifiable(_tasks);
  List<Task> get pendingTasks => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  bool addTask(Task task) {
    if (_taskIds.contains(task.id)) return false;
    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }

  void addTaskOrThrow(Task task) {
    if (_taskIds.contains(task.id)) throw DuplicateTaskException(task.id);
    if (task.title.trim().isEmpty) throw InvalidTaskDataException('title', 'cannot be empty');
    addTask(task);
  }

  Result<Task> addTaskSafe(Task task) {
    try {
      if (_taskIds.contains(task.id)) return Failure('Task with ID "${task.id}" already exists');
      if (task.title.trim().isEmpty) return Failure('Task title cannot be empty');
      addTask(task);
      return Success(task);
    } catch (e) {
      return Failure('Failed to add task: $e');
    }
  }

  Task? findTaskById(String id) => _taskMap[id];

  Result<Task> findTaskSafe(String id) {
    final t = _taskMap[id];
    if (t == null) return Failure('Task with ID "$id" not found');
    return Success(t);
  }

  // New: find by title (partial, case-insensitive)
  List<Task> findTasksByTitle(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _tasks.where((t) => t.title.toLowerCase().contains(q)).toList();
  }

  bool removeTask(String id) {
    final t = _taskMap[id];
    if (t == null) return false;
    _tasks.remove(t);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }

  void removeTaskOrThrow(String id) {
    if (!_taskIds.contains(id)) throw TaskNotFoundException(id);
    removeTask(id);
  }

  // New: update task fields by id
  bool updateTask(String id, {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final task = _taskMap[id];
    if (task == null) return false;
    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
    return true;
  }

  void updateTaskOrThrow(String id, {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final ok = updateTask(id, title: title, description: description, dueDate: dueDate, isCompleted: isCompleted);
    if (!ok) throw TaskNotFoundException(id);
  }

  List<Task> getTasksDueWithin(int days) {
    final deadline = DateTime.now().add(Duration(days: days));
    return _tasks.where((task) => task.dueDate != null && task.dueDate!.isBefore(deadline) && !task.isCompleted).toList();
  }

  Map<String, int> getTaskStats() {
    return {
      'total': _tasks.length,
      'pending': pendingTasks.length,
      'completed': completedTasks.length,
      'overdue': _tasks.where((t) => t.isOverdue()).length,
    };
  }
}
