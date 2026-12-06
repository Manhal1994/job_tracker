import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';

/// In-memory remote used for tests and when no backend is configured.
class FakeRemoteDataSource implements RemoteApplicationDataSource {
  final Map<String, SyncRecord> records = {};
  bool offline = false;

  @override
  Future<void> push(List<SyncRecord> list) async {
    if (offline) throw Exception('offline');
    for (final r in list) {
      records[r.application.id] = r;
    }
  }

  @override
  Future<List<SyncRecord>> pull() async {
    if (offline) throw Exception('offline');
    return records.values.toList();
  }
}
