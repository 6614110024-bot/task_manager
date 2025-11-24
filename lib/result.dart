// lib/result.dart
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
  @override String toString() => 'Success($value)';
}

class Failure<T> extends Result<T> {
  final String error;
  final Exception? exception;
  const Failure(this.error, [this.exception]);
  @override String toString() => 'Failure($error)';
}

extension ResultExtension<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
  T? get valueOrNull {
    return switch (this) {
      Success(:final value) => value,
      Failure() => null,
    };
  }
  T valueOr(T defaultValue) {
    return switch (this) {
      Success(:final value) => value,
      Failure() => defaultValue,
    };
  }
  Result<R> map<R>(R Function(T) transform) {
    return switch (this) {
      Success(:final value) => Success(transform(value)),
      Failure(:final error, :final exception) => Failure(error, exception),
    };
  }
  void onSuccess(void Function(T) action) {
    if (this case Success(:final value)) action(value);
  }
  void onFailure(void Function(String) action) {
    if (this case Failure(:final error)) action(error);
  }
}
