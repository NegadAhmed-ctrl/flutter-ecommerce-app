import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// El-Class dah biwereth men BlocObserver 3ashan y-monitor kull el-Blocs w el-Cubits fel-app
class MyBlocObserver extends BlocObserver {
  // Bi اشتغل awel ma ay Bloc aw Cubit yetkarren (Create)
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    debugPrint('onCreate -- ${bloc.runtimeType}');
  }

  // Bi اشتغل awel ma t-send Event gded l-el-Bloc
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    debugPrint('onEvent -- ${bloc.runtimeType}, $event');
  }

  // Bi اشتغل لما الـ State t-atghayar (Old State -> New State)
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    debugPrint('onChange -- ${bloc.runtimeType}, $change');
  }

  // Bi اشتغل لما y7sal Transition بين State w State fe el-Bloc
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    debugPrint('onTransition -- ${bloc.runtimeType}, $transition');
  }

  // Bi اشتغل لما y7sal Error gwa ay Bloc aw Cubit
  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    debugPrint('onError -- ${bloc.runtimeType}, $error');
    super.onError(bloc, error, stackTrace);
  }

  // Bi اشتغل لما el-Bloc y-atqafel (Close/Dispose)
  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    debugPrint('onClose -- ${bloc.runtimeType}');
  }
}
