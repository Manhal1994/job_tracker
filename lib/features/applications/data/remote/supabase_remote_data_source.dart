import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Table schema and row level security: see docs/supabase.sql.
class SupabaseRemoteDataSource implements RemoteApplicationDataSource {
  SupabaseRemoteDataSource(this._client);
  final SupabaseClient _client;

  static const _table = 'applications';

  @override
  Future<void> push(List<SyncRecord> records) async {
    if (records.isEmpty) return;
    await _client.from(_table).upsert([
      for (final r in records)
        {
          'id': r.application.id,
          'company': r.application.company,
          'position': r.application.position,
          'status': r.application.status.index,
          'applied_at': r.application.appliedAt.toUtc().toIso8601String(),
          'notes': r.application.notes,
          'follow_up_at':
              r.application.followUpAt?.toUtc().toIso8601String(),
          'updated_at': r.updatedAt.toUtc().toIso8601String(),
          'deleted': r.deleted,
        },
    ]);
  }

  @override
  Future<List<SyncRecord>> pull() async {
    final rows = await _client.from(_table).select();
    return [
      for (final m in rows)
        SyncRecord(
          application: JobApplication(
            id: m['id'] as String,
            company: m['company'] as String,
            position: m['position'] as String,
            status: ApplicationStatus.values[m['status'] as int],
            appliedAt: DateTime.parse(m['applied_at'] as String),
            notes: m['notes'] as String? ?? '',
            followUpAt: m['follow_up_at'] == null
                ? null
                : DateTime.parse(m['follow_up_at'] as String),
          ),
          updatedAt: DateTime.parse(m['updated_at'] as String),
          deleted: m['deleted'] as bool? ?? false,
        ),
    ];
  }
}
