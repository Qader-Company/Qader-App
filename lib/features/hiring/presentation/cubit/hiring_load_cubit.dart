import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';

class HiringLoadState<T> {
  const HiringLoadState({this.loading = false, this.data, this.failure});
  final bool loading;
  final T? data;
  final Failure? failure;
}

/// Loads one thing to show (a payment review, a hired talent) and keeps it
/// while it reloads.
class HiringLoadCubit<T> extends Cubit<HiringLoadState<T>> {
  HiringLoadCubit(this._read) : super(HiringLoadState<T>(loading: true));
  final Future<Either<Failure, T>> Function() _read;

  Future<void> load() async {
    emit(HiringLoadState<T>(loading: true, data: state.data));
    final result = await _read();
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => HiringLoadState<T>(failure: failure, data: state.data),
        (data) => HiringLoadState<T>(data: data),
      ),
    );
  }
}
