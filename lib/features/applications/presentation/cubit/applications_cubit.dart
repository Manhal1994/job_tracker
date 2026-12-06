import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:job_tracker/features/applications/domain/usecases/change_status.dart';

sealed class ApplicationsState extends Equatable {
  const ApplicationsState();
  @override
  List<Object?> get props => [];
}

class ApplicationsLoading extends ApplicationsState {
  const ApplicationsLoading();
}

class ApplicationsEmpty extends ApplicationsState {
  const ApplicationsEmpty();
}

class ApplicationsLoaded extends ApplicationsState {
  const ApplicationsLoaded(this.items);
  final List<JobApplication> items;
  @override
  List<Object?> get props => [items];
}

class ApplicationsError extends ApplicationsState {
  const ApplicationsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ApplicationsCubit extends Cubit<ApplicationsState> {
  ApplicationsCubit(this._repository, this._changeStatus)
      : super(const ApplicationsLoading());

  final ApplicationRepository _repository;
  final ChangeStatus _changeStatus;
  StreamSubscription<List<JobApplication>>? _sub;

  void start() {
    _sub = _repository.watchAll().listen(
      (items) => emit(
        items.isEmpty ? const ApplicationsEmpty() : ApplicationsLoaded(items),
      ),
      onError: (Object e) => emit(ApplicationsError(e.toString())),
    );
  }

  Future<void> moveTo(JobApplication app, ApplicationStatus status) async {
    final result = await _changeStatus(app, status);
    result.when(
      success: (_) {},
      failure: (f) => emit(ApplicationsError(f.message)),
    );
  }

  Future<void> save(JobApplication app) async {
    final result = await _repository.save(app);
    result.when(
      success: (_) {},
      failure: (f) => emit(ApplicationsError(f.message)),
    );
  }

  Future<void> remove(String id) async {
    final result = await _repository.delete(id);
    result.when(
      success: (_) {},
      failure: (f) => emit(ApplicationsError(f.message)),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
