import 'package:flutter/material.dart';
import '../api/todo_api.dart';
import '../models/todo.dart';

//this needs to change for the retry test
const _path = '/todos';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _todos = <Todo>[];
  final _input = TextEditingController();
  final _log = <String>[];
  int _nextId = 1000;
  bool _loading = true;
  String? _error;

  Todo? _lastDeletedTodo;
  int? _lastDeletedIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _log.clear();
    });
    try {
      final todos = await fetchTodos(
        path: _path,
        onLog: (m) => setState(() => _log.add(m)),
      );
      setState(() {
        _todos
          ..clear()
          ..addAll(todos);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not load todos';
        _loading = false;
      });
    }
  }

  void _add() {
    if (_input.text.isEmpty) return;
    setState(() {
      _todos.add(Todo(
        userId: 1,
        id: _nextId++,
        title: _input.text,
        completed: false,
      ));
    });
    _input.clear();
  }

  void _toggle(Todo todo) {
    final i = _todos.indexWhere((t) => t.id == todo.id);
    setState(() => _todos[i] = todo.copyWith(completed: !todo.completed));
  }

  void _remove(Todo todo) {
    setState(() => _todos.removeWhere((t) => t.id == todo.id));
  }

  void _restore() {
    if (_lastDeletedTodo != null && _lastDeletedIndex != null) {
      setState(() {
        _todos.insert(_lastDeletedIndex!, _lastDeletedTodo!);
      });
    }
  }

  int _countDone() => _todos.where((t) => t.completed).length;

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_todos.isEmpty) return const Center(child: Text('Nothing to do yet.'));

    return ListView.builder(
      itemCount: _todos.length,
      itemBuilder: (context, i) {
        final todo = _todos[i];
        return Dismissible(
          key: ValueKey(todo.id),
          direction: DismissDirection.endToStart,
          background: Container(color: Colors.red),
          onDismissed: (_) {
            _lastDeletedIndex = _todos.indexOf(todo);
            _lastDeletedTodo = todo;
            _remove(todo);

            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Todo deleted'),
                action: SnackBarAction(label: 'Undo', onPressed: _restore),
              ),
            );
          },
          child: TodoTile(todo: todo, onToggle: () => _toggle(todo)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Todo (Done: ${_countDone()})')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _input,
              decoration: const InputDecoration(hintText: 'Enter new todo'),
            ),
          ),
          Expanded(child: _buildList()),
          // Retry log, visible on screen for the presentation
          if (_log.isNotEmpty)
            Container(
              height: 120,
              width: double.infinity,
              color: Colors.black12,
              padding: const EdgeInsets.all(8),
              child: ListView(
                children: [
                  const Text('Retry log',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ..._log.map(Text.new),
                ],
              ),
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
