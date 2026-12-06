import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

/// Syncs on start, after every local write, and whenever the device comes
/// back online.
class SyncService {
  SyncService(this._repository, this._connectivity);

  final ApplicationRepository _repository;
  final Stream<List<ConnectivityResult>> _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  void start() {
    requestSync();
    _sub = _connectivity.listen((results) {
      if (!results.contains(ConnectivityResult.none)) requestSync();
    });
  }

  void requestSync() => unawaited(_repository.sync());

  Future<void> dispose() async {
    await _sub?.cancel();
  }
}
