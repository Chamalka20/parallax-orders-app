import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';

/// One state type for every "load something from the API" screen.
sealed class ViewState<T> {
  const ViewState();
}

class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();
}

class ViewLoaded<T> extends ViewState<T> {
  const ViewLoaded(this.data);
  final T data;
}

class ViewFailure<T> extends ViewState<T> {
  const ViewFailure(this.message);
  final String message;
}

/// Base cubit: call [run] with the repository call; it emits
/// loading -> loaded / failure.
abstract class LoadCubit<T> extends Cubit<ViewState<T>> {
  LoadCubit() : super(ViewLoading<T>());

  Future<void> run(Future<T> Function() task) async {
    emit(ViewLoading<T>());
    try {
      final data = await task();
      if (!isClosed) emit(ViewLoaded<T>(data));
    } on AppException catch (e) {
      if (!isClosed) emit(ViewFailure<T>(e.message));
    } catch (_) {
      if (!isClosed) emit(ViewFailure<T>('Something went wrong.'));
    }
  }
}
