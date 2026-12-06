import 'package:drift/drift.dart';
import 'package:job_tracker/core/database/app_database.dart';
import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';

JobApplication rowToEntity(ApplicationRow r) => JobApplication(
      id: r.id,
      company: r.company,
      position: r.position,
      status: ApplicationStatus.values[r.status],
      appliedAt: r.appliedAt,
      notes: r.notes,
      followUpAt: r.followUpAt,
    );

SyncRecord rowToRecord(ApplicationRow r) => SyncRecord(
      application: rowToEntity(r),
      updatedAt: r.updatedAt,
      deleted: r.deleted,
    );

ApplicationsCompanion toCompanion(
  JobApplication a, {
  required DateTime updatedAt,
  bool deleted = false,
  bool synced = false,
}) =>
    ApplicationsCompanion(
      id: Value(a.id),
      company: Value(a.company),
      position: Value(a.position),
      status: Value(a.status.index),
      appliedAt: Value(a.appliedAt),
      notes: Value(a.notes),
      followUpAt: Value(a.followUpAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
    );
