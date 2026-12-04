import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/models/todo.dart';
import 'package:flutter_application_1/todos/bloc/todo_bloc.dart';
import 'package:flutter_application_1/todos/bloc/todo_event.dart';
import 'package:flutter_application_1/todos/bloc/todo_state.dart';
import 'package:flutter_application_1/todos/todo_repository.dart';
import 'package:mocktail/mocktail.dart';

class FakeTodoRepository extends Mock implements TodoRepository {}

void main() {
  final repo = FakeTodoRepository();

  blocTest<TodoBloc, TodoState>(
    'add then toggle emits two states in order',
    build: () => TodoBloc(repo),
    act: (bloc) => bloc
      ..add(AddTodo('Milk'))
      ..add(ToggleTodo(1)),
    expect: () => [
      TodoState(todos: [Todo(id: 1, title: 'Milk')]),
      TodoState(todos: [Todo(id: 1, title: 'Milk', completed: true)]),
    ],
  );
}
