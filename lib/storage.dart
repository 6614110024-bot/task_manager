// lib/storage.dart
import 'dart:io';
import 'dart:convert';
import 'task.dart';
import 'exceptions.dart';

class TaskStorage {
  final String filePath;
  TaskStorage(this.filePath);

  Future<void> saveTasksOrThrow(List<Task> tasks) async {
    try {
      final file = File(filePath);
      final jsonList = tasks.map((t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'dueDate': t.dueDate?.toIso8601String(),
        'isCompleted': t.isCompleted,
      }).toList();
      final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
      await file.writeAsString(jsonString);
    } on FileSystemException catch (e) {
      throw StorageException('save', e.message);
    } catch (e) {
      throw StorageException('save', e.toString());
    }
  }

  Future<List<Task>> loadTasksOrThrow() async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return [];
      final jsonString = await file.readAsString();
      if (jsonString.trim().isEmpty) return [];
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) {
        try {
          return Task(
            id: json['id'] as String,
            title: json['title'] as String,
            description: json['description'] as String? ?? '',
            dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
            isCompleted: json['isCompleted'] as bool? ?? false,
          );
        } catch (e) {
          throw StorageException('load', 'Invalid task data: ${json['id'] ?? 'unknown'}');
        }
      }).toList();
    } on FileSystemException catch (e) {
      throw StorageException('load', e.message);
    } on FormatException catch (e) {
      throw StorageException('load', 'Invalid JSON: ${e.message}');
    } catch (e) {
      if (e is StorageException) rethrow;
      throw StorageException('load', e.toString());
    }
  }

  Future<bool> clearTasks() async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> simulateNetworkDelay() async {
    await Future.delayed(Duration(seconds: 2));
  }
}
