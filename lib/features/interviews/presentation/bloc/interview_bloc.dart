import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/candidates_datasource_impl.dart';
import 'interview_event.dart';
import 'interview_state.dart';

class InterviewBloc extends Bloc<InterviewEvent, InterviewState> {
  final CandidatesDataSourceImpl _candidatesDataSource;

  InterviewBloc({
    required CandidatesDataSourceImpl candidatesDataSource,
  })  : _candidatesDataSource = candidatesDataSource,
        super(const InterviewInitial()) {

    on<SetPendingCandidate>(_onSetPendingCandidate);
    on<CreateInterviewForPendingCandidate>(_onCreateInterviewForPendingCandidate);
    on<ClearPendingCandidate>(_onClearPendingCandidate);
  }

  void _onSetPendingCandidate(
      SetPendingCandidate event,
      Emitter<InterviewState> emit,
      ) {
    emit(InterviewWithPendingCandidate(
      candidateId: event.candidateId,
      candidateName: event.candidateName,
    ));
  }

  void _onCreateInterviewForPendingCandidate(
      CreateInterviewForPendingCandidate event,
      Emitter<InterviewState> emit,
      ) async {
    // Verificar que hay un candidato pendiente
    if (state is! InterviewWithPendingCandidate) {
      emit(const InterviewError(message: 'No hay candidato pendiente para crear entrevista'));
      return;
    }

    final currentState = state as InterviewWithPendingCandidate;

    // Emitir estado de carga
    emit(InterviewCreating(
      candidateId: currentState.candidateId,
      candidateName: currentState.candidateName,
    ));

    try {
      // Crear la entrevista en la base de datos
      const adminUserId = 1; // Hardcoded por ahora

      final interview = await _candidatesDataSource.createInterview(
        idCandidate: currentState.candidateId,
        idJob: event.jobId,
        idUser: adminUserId,
      );

      // Emitir estado de éxito
      emit(InterviewCreated(
        interviewId: interview.idInterview!,
        candidateName: currentState.candidateName,
        jobRole: event.jobRole,
      ));

      // Limpiar estado después de un tiempo
      await Future.delayed(const Duration(seconds: 3));
      emit(const InterviewInitial());

    } catch (e) {
      emit(InterviewError(message: 'Error al crear entrevista: ${e.toString()}'));
    }
  }

  void _onClearPendingCandidate(
      ClearPendingCandidate event,
      Emitter<InterviewState> emit,
      ) {
    emit(const InterviewInitial());
  }
}