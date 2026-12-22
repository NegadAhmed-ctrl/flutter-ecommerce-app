import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// بيراقب كل الـ Blocs والـ Cubits في الـ app ويطبع اللي بيحصل في الـ console
class MyBlocObserver extends BlocObserver {
  // أول ما أي Bloc أو Cubit يتعمل
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    debugPrint('onCreate -- ${bloc.runtimeType}');
  }

  // لما event جديد يتبعت لـ Bloc
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    debugPrint('onEvent -- ${bloc.runtimeType}, $event');
  }

  // لما الـ state تتغير (القديمة -> الجديدة)
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    debugPrint('onChange -- ${bloc.runtimeType}, $change');
  }

  // لما يحصل transition بين state والتانية في Bloc
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    debugPrint('onTransition -- ${bloc.runtimeType}, $transition');
  }

  // لما يحصل error جوه أي Bloc أو Cubit
  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    debugPrint('onError -- ${bloc.runtimeType}, $error');
    super.onError(bloc, error, stackTrace);
  }

  // لما الـ Bloc يتقفل (close)
  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    debugPrint('onClose -- ${bloc.runtimeType}');
  }
}
