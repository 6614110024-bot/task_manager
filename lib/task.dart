// lib/task.dart
import 'dart:core';

class Task {
  final String id;
  String title;
  String description;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.isCompleted = false,
  });

  void complete() {
    isCompleted = true;
  }

  bool isOverdue() {
    final due = dueDate;
    if (due == null) return false;
    return DateTime.now().isAfter(due);
  }

  @override
  String toString() {
    final status = isCompleted ? 'Completed' : 'Pending';
    final due = dueDate != null
        ? 'Due: ${dueDate!.toLocal().toString().split(' ')[0]}'
        : 'No due date';
    return 'Task: $title ($status) - $due';
  }
}

class PriorityTask extends Task {
  final int priority;
  PriorityTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    this.priority = 2,
  }) : assert(priority >= 1 && priority <= 3, 'Priority 1..3');

  String get priorityLabel {
    return switch (priority) {
      1 => 'High',
      2 => 'Medium',
      3 => 'Low',
      _ => 'Unknown'
    };
  }

  @override
  String toString() => '${super.toString()} [Priority: $priorityLabel]';
}

class RecurringTask extends Task {
  final int intervalDays;
  DateTime? lastCompleted;

  RecurringTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    required this.intervalDays,
    this.lastCompleted,
  }) : assert(intervalDays > 0, 'intervalDays > 0');

  DateTime? getNextDueDate() {
    final last = lastCompleted ?? dueDate;
    if (last == null) return null;
    return last.add(Duration(days: intervalDays));
  }

  @override
  void complete() {
    lastCompleted = DateTime.now();
    dueDate = getNextDueDate();
    isCompleted = false;
  }

  @override
  String toString() =>
      '${super.toString()} [Repeats every $intervalDays days]';
}
