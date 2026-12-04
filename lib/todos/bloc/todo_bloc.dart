import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/todo.dart';
import '../todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc(this._repo) : super(const TodoState()) {
    on<LoadTodos>(_onLoad);
    on<AddTodo>(_onAdd);
    on<ToggleTodo>(_onToggle);
    on<RemoveTodo>(_onRemove);
    on<RestoreTodo>(_onRestore);
  }

  final TodoRepository _repo;

  Future<void> _onLoad(LoadTodos e, Emitter<TodoState> emit) async {
    emit(state.copyWith(loading: true, failed: false, log: const []));
    try {
      final todos = await _repo.fetchTodos(onLog: (m) {
        if (!emit.isDone) emit(state.copyWith(log: [...state.log, m]));
      });
      emit(state.copyWith(todos: todos, loading: false));
    } catch (_) {
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  void _onAdd(AddTodo e, Emitter<TodoState> emit) {
    final nextId = state.todos.fold<int>(0, (m, t) => t.id > m ? t.id : m) + 1;
    emit(state.copyWith(
      todos: [...state.todos, Todo(id: nextId, title: e.title)],
    ));
  }

  void _onToggle(ToggleTodo e, Emitter<TodoState> emit) {
    emit(state.copyWith(todos: [
      for (final t in state.todos)
        if (t.id == e.id) t.copyWith(completed: !t.completed) else t,
    ]));
  }

  void _onRemove(RemoveTodo e, Emitter<TodoState> emit) {
    emit(state.copyWith(
      todos: state.todos.where((t) => t.id != e.id).toList(),
    ));
  }

  void _onRestore(RestoreTodo e, Emitter<TodoState> emit) {
    final list = [...state.todos];
    list.insert(e.index.clamp(0, list.length), e.todo);
    emit(state.copyWith(todos: list));
  }
}
