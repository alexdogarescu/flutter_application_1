import 'dart:math';
import 'package:dio/dio.dart';
import '../models/todo.dart';


class TodoRepository {
  TodoRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));

  final Dio _dio;

  //to retry hcange this
  Future<List<Todo>> fetchTodos({
    String path = '/nope',
    void Function(String)? onLog,
  }) {
    return _withRetry(() async {
      final res = await _dio.get(path);
      final raw = res.data as List<dynamic>;
      return raw.map((j) => Todo.fromJson(j as Map<String, dynamic>)).toList();
    }, onLog: onLog);
  }

  //the delay
  Future<T> _withRetry<T>(
    Future<T> Function() op, {
    void Function(String)? onLog,
  }) async {
    for (var i = 0;; i++) {
      try {
        return await op();
      } catch (e) {
        if (i == 4) {
          onLog?.call('Attempt ${i + 1} failed. Giving up.');
          rethrow;
        }
        final base = 400 * (1 << i);
        final delay = base + Random().nextInt(base);
        onLog?.call('Attempt ${i + 1} failed. Retrying in $delay ms');
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }
}
