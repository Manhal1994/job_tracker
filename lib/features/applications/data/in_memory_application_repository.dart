import 'dart:async';

import 'package:job_tracker/core/result/result.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

/// Temporary repository so the UI runs before the Drift database exists.
/// Also used by widget and integration tests.
class InMemoryApplicationRepository implements ApplicationRepository {
  InMemoryApplicationRepository([List<JobApplication> seed = const []])
      : _items = [...seed];

  final List<JobApplication> _items;
  final _controller = StreamController<List<JobApplication>>.broadcast();

  void _emit() => _controller.add(List.unmodifiable(_items));

  @override
  Stream<List<JobApplication>> watchAll() async* {
    yield List.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<Result<void>> save(JobApplication application) async {
    final index = _items.indexWhere((a) => a.id == application.id);
    if (index == -1) {
      _items.add(application);
    } else {
      _items[index] = application;
    }
    _emit();
    return const Ok(null);
  }

  @override
  Future<Result<void>> delete(String id) async {
    _items.removeWhere((a) => a.id == id);
    _emit();
    return const Ok(null);
  }

  @override
  Future<Result<void>> sync() async => const Ok(null);
}
