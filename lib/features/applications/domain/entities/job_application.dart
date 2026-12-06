import 'package:equatable/equatable.dart';

enum ApplicationStatus { applied, interview, offer, rejected }

class JobApplication extends Equatable {
  const JobApplication({
    required this.id,
    required this.company,
    required this.position,
    required this.status,
    required this.appliedAt,
    this.notes = '',
    this.followUpAt,
  });

  final String id;
  final String company;
  final String position;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final String notes;
  final DateTime? followUpAt;

  JobApplication copyWith({
    String? company,
    String? position,
    ApplicationStatus? status,
    String? notes,
    DateTime? followUpAt,
  }) =>
      JobApplication(
        id: id,
        company: company ?? this.company,
        position: position ?? this.position,
        status: status ?? this.status,
        appliedAt: appliedAt,
        notes: notes ?? this.notes,
        followUpAt: followUpAt ?? this.followUpAt,
      );

  @override
  List<Object?> get props =>
      [id, company, position, status, appliedAt, notes, followUpAt];
}
