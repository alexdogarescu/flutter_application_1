import 'dart:math';
import 'package:dio/dio.dart';
import '../models/todo.dart';

final _dio = Dio(BaseOptions(
  baseUrl: 'https://jsonplaceholder.typicode.com',
));


Future<List<Todo>> fetchTodos({
  String path = '/todos',
  void Function(String)? onLog,
}) {
  return withRetry(() async {
    final res = await _dio.get(path);
    final raw = res.data as List<dynamic>;
    return raw.map((j) => Todo.fromJson(j as Map<String, dynamic>)).toList();
  }, onLog: onLog);
}

//5 attempts. delay: 400ms, doubling as it goes on
//plus a random jitter of 0..delay so retries don't line up.
Future<T> withRetry<T>(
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
