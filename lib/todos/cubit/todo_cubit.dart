import 'package:flutter_bloc/flutter_bloc.dart';
import '../../api/todo_api.dart'; //only for Task I
import '../../models/todo.dart';
import 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit() : super(const TodoState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false, log: const []));
    try {
      final todos = await fetchTodos(onLog: (m) {
        if (!isClosed) emit(state.copyWith(log: [...state.log, m]));
      });
      if (isClosed) return;
      emit(state.copyWith(todos: todos, loading: false));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  void add(String title) {
    final nextId = state.todos.fold<int>(0, (m, t) => t.id > m ? t.id : m) + 1;
    emit(state.copyWith(
      todos: [...state.todos, Todo(id: nextId, title: title)],
    ));
  }

  void toggle(int id) => emit(state.copyWith(todos: [
        for (final t in state.todos)
          if (t.id == id) t.copyWith(completed: !t.completed) else t,
      ]));

  void remove(int id) => emit(state.copyWith(
        todos: state.todos.where((t) => t.id != id).toList(),
      ));

  void restore(Todo todo, int index) {
    final list = [...state.todos];
    list.insert(index.clamp(0, list.length), todo);
    emit(state.copyWith(todos: list));
  }
}
