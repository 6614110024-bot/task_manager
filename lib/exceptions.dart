// lib/exceptions.dart
class TaskException implements Exception {
  final String message;
  final String? details;
  TaskException(this.message, [this.details]);
  @override
  String toString() =>
      details != null ? 'TaskException: $message\nDetails: $details' : 'TaskException: $message';
}

class DuplicateTaskException extends TaskException {
  DuplicateTaskException(String id) : super('Task with ID "$id" already exists');
}

class TaskNotFoundException extends TaskException {
  TaskNotFoundException(String id) : super('Task with ID "$id" not found');
}

class InvalidTaskDataException extends TaskException {
  InvalidTaskDataException(String field, String reason)
      : super('Invalid task data', 'Field "$field": $reason');
}

class StorageException extends TaskException {
  StorageException(String op, String reason) : super('Storage failed', '$op: $reason');
}
