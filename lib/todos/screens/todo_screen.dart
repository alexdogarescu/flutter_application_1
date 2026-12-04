import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/todo.dart';
//task II (Bloc)
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
//task I (Cubit)
// import '../cubit/todo_cubit.dart';
// import '../cubit/todo_state.dart';
 
//task I lines are commented directly under
 
//everything comes from the bloc
class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});
  @override
  State<TodoScreen> createState() => _TodoScreenState();
}
 
class _TodoScreenState extends State<TodoScreen> {
  final _input = TextEditingController();
 
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }
 
  void _add() {
    final title = _input.text.trim();
    if (title.isEmpty) return;
    context.read<TodoBloc>().add(AddTodo(title));
    // context.read<TodoCubit>().add(title);
    _input.clear();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<TodoBloc, TodoState>(
          // title: BlocBuilder<TodoCubit, TodoState>(
          builder: (context, state) => Text(
              'Todo (Done: ${state.todos.where((t) => t.completed).length})'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _input,
              decoration: const InputDecoration(hintText: 'Enter new todo'),
            ),
          ),
          Expanded(
            child: BlocBuilder<TodoBloc, TodoState>(
              // child: BlocBuilder<TodoCubit, TodoState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.failed) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load todos'),
                        TextButton(
                          onPressed: () =>
                              context.read<TodoBloc>().add(LoadTodos()),
                              // context.read<TodoCubit>().load(),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                if (state.todos.isEmpty) {
                  return const Center(child: Text('Nothing to do yet.'));
                }
                return ListView.builder(
                  itemCount: state.todos.length,
                  itemBuilder: (context, i) {
                    final todo = state.todos[i];
                    return Dismissible(
                      key: ValueKey(todo.id),
                      direction: DismissDirection.endToStart,
                      background: Container(color: Colors.red),
                      onDismissed: (_) {
                        final bloc = context.read<TodoBloc>();
                        // final bloc = context.read<TodoCubit>();
                        bloc.add(RemoveTodo(todo.id));
                        // bloc.remove(todo.id);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Todo deleted'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => bloc.add(RestoreTodo(todo, i)),
                              // onPressed: () => bloc.restore(todo, i),
                            ),
                          ),
                        );
                      },
                      child: TodoTile(
                        todo: todo,
                        onToggle: () =>
                            context.read<TodoBloc>().add(ToggleTodo(todo.id)),
                            // context.read<TodoCubit>().toggle(todo.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          //retry log
          BlocBuilder<TodoBloc, TodoState>(
            // BlocBuilder<TodoCubit, TodoState>(
            buildWhen: (p, c) => p.log != c.log,
            builder: (context, state) {
              if (state.log.isEmpty) return const SizedBox.shrink();
              return Container(
                height: 120,
                width: double.infinity,
                color: Colors.black12,
                padding: const EdgeInsets.all(8),
                child: ListView(
                  children: [
                    const Text('Retry log',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    ...state.log.map(Text.new),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}
 
class TodoTile extends StatelessWidget {
  const TodoTile({super.key, required this.todo, required this.onToggle});
  final Todo todo;
  final VoidCallback onToggle;
 
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: todo.completed,
          onChanged: (_) => onToggle(),
        ),
        title: Text(todo.title),
      ),
    );
  }
}
 