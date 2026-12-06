import 'package:equatable/equatable.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

class SyncRecord extends Equatable {
  const SyncRecord({
    required this.application,
    required this.updatedAt,
    this.deleted = false,
  });

  final JobApplication application;
  final DateTime updatedAt;
  final bool deleted;

  @override
  List<Object?> get props => [application, updatedAt, deleted];
}

/// Implementations throw an [Exception] when the network is unavailable.
abstract interface class RemoteApplicationDataSource {
  Future<void> push(List<SyncRecord> records);
  Future<List<SyncRecord>> pull();
}
