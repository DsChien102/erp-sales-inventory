import 'package:flutter_bloc/flutter_bloc.dart';

/// Rời màn khi dữ liệu còn đang tải thì cubit đã đóng: bỏ qua kết quả về muộn
/// thay vì ném "Cannot emit new states after calling close".
mixin SafeEmit<State> on Cubit<State> {
  @override
  void emit(State state) {
    if (isClosed) return;
    super.emit(state);
  }
}
