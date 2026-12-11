import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/auth_repository.dart';

enum ForgotStatus { initial, loading, success, failure }

class ForgotPasswordState extends Equatable {
  final ForgotStatus status;
  final String? message;
  const ForgotPasswordState({this.status = ForgotStatus.initial, this.message});

  @override
  List<Object?> get props => [status, message];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final AuthRepository _repo;
  ForgotPasswordCubit(this._repo) : super(const ForgotPasswordState());

  Future<void> submit(String email) async {
    emit(const ForgotPasswordState(status: ForgotStatus.loading));
    try {
      await _repo.forgotPassword(email);
      emit(const ForgotPasswordState(
        status: ForgotStatus.success,
        message: 'Reset instructions sent to your email.',
      ));
    } on AppException catch (e) {
      emit(ForgotPasswordState(
          status: ForgotStatus.failure, message: e.message));
    } catch (_) {
      emit(const ForgotPasswordState(
        status: ForgotStatus.failure,
        message: 'Something went wrong. Please try again.',
      ));
    }
  }
}
