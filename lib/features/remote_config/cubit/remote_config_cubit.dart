import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/features/remote_config/cubit/remote_config_state.dart';
import 'package:flutter_bloc_project_starter/firebase/services/remote_config_service.dart';

class RemoteConfigCubit extends Cubit<RemoteConfigState> {
  RemoteConfigCubit({
    required RemoteConfigService remoteConfig,
  })  : _remoteConfig = remoteConfig,
        super(RemoteConfigState.initial()) {
    unawaited(_initialize());
  }

  final RemoteConfigService _remoteConfig;
  StreamSubscription<ProgressIndicatorType>? _progressSub;
  StreamSubscription<dynamic>? _issuesSub;
  Timer? _periodicRefresh;

  static const Duration _refreshInterval = Duration(minutes: 5);

  Future<void> _initialize() async {
    await _remoteConfig.initialize();

    _progressSub = _remoteConfig.progressIndicatorTypeStream.listen(
      (type) => emit(state.copyWith(progressIndicatorType: type)),
    );

    _issuesSub = _remoteConfig.issueDisclaimersStream.listen(
      (items) => emit(state.copyWith(issueDisclaimers: items)),
    );

    // Make sure we fetch at least once on start.
    unawaited(_remoteConfig.refresh());

    // Remote Config does not push updates by itself; we periodically fetch so
    // changes in Firebase Console appear in the running app without an update.
    _periodicRefresh = Timer.periodic(_refreshInterval, (_) {
      unawaited(_remoteConfig.refresh());
    });
  }

  @override
  Future<void> close() async {
    _periodicRefresh?.cancel();
    await _progressSub?.cancel();
    await _issuesSub?.cancel();
    return super.close();
  }
}

