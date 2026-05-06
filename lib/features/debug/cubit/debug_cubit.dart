import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';

import 'debug_state.dart';

class DebugCubit extends Cubit<DebugState> {
  DebugCubit({required MessagingService messaging})
      : _messaging = messaging,
        super(const DebugState.initial());

  final MessagingService _messaging;

  Future<void> load() async {
    emit(state.copyWith(loadingToken: true));
    try {
      // On iOS simulator / missing APNs capability, getToken may be null.
      // Also avoid leaving UI in an infinite loading state.
      await _messaging.requestPermission().timeout(const Duration(seconds: 6));
      await _messaging.startTokenSync();
      final token = await _messaging.getToken().timeout(
            const Duration(seconds: 6),
            onTimeout: () => null,
          );
      emit(
        state.copyWith(
          token: token,
          reminderSubscribed: _messaging.isReminderTopicSubscribed,
        ),
      );
    } catch (_) {
      emit(state.copyWith(token: null));
    } finally {
      emit(state.copyWith(loadingToken: false));
    }
  }

  Future<void> subscribeReminder() async {
    if (state.topicBusy) return;
    emit(state.copyWith(topicBusy: true));
    try {
      await _messaging.subscribeToTopic('reminder');
      emit(state.copyWith(reminderSubscribed: true));
    } finally {
      emit(state.copyWith(topicBusy: false));
    }
  }

  Future<void> unsubscribeReminder() async {
    if (state.topicBusy) return;
    emit(state.copyWith(topicBusy: true));
    try {
      await _messaging.unsubscribeFromTopic('reminder');
      emit(state.copyWith(reminderSubscribed: false));
    } finally {
      emit(state.copyWith(topicBusy: false));
    }
  }
}

