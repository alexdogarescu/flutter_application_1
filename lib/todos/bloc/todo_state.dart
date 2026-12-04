import 'package:equatable/equatable.dart';
import '../../models/todo.dart';

class TodoState extends Equatable {
  final List<Todo> todos;
  final bool loading;
  final bool failed;
  final List<String> log;

  const TodoState({
    this.todos = const [],
    this.loading = false,
    this.failed = false,
    this.log = const [],
  });

  TodoState copyWith({
    List<Todo>? todos,
    bool? loading,
    bool? failed,
    List<String>? log,
  }) =>
      TodoState(
        todos: todos ?? this.todos,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
        log: log ?? this.log,
      );

  @override
  List<Object?> get props => [todos, loading, failed, log];
}
