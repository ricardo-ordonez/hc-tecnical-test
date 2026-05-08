import 'package:bloc/bloc.dart';

class PerformanceToggleCubit extends Cubit<bool> {
  PerformanceToggleCubit() : super(false);

  void toggle() => emit(!state);
}