import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/services/credentials_loader.dart';
import 'package:flutter_bloc_project_starter/features/connectivity/cubit/connectivity_cubit.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/cubit/deep_link_cubit.dart';
import 'package:flutter_bloc_project_starter/features/remote_config/cubit/remote_config_cubit.dart';
import 'package:flutter_bloc_project_starter/features/web_socket/cubit/web_socket_cubit.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/services/water_deep_link_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/remote_config_service.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/theme/theme.dart';
import '../services/theme_box.dart';

class GlobalBlocProvider extends StatelessWidget {
  const GlobalBlocProvider({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Add here your BLoC/Cubits you are about to use through multiple screens
        BlocProvider(
          create: (context) =>
              ThemeBloc(Hive.box(ThemeBox.name))..add(const InitTheme()),
        ),
        BlocProvider(
          create: (context) =>
              ConnectivityCubit(credentials: GetIt.I.get<Credentials>()),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => RemoteConfigCubit(
            remoteConfig: InjectorModule.locator<RemoteConfigService>(),
          ),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => DeepLinkCubit(
            service: InjectorModule.locator<WaterDeepLinkService>(),
          ),
          lazy: false,
        ),
        BlocProvider(
          create: (context) =>
              WebSocketCubit(webSocketService: InjectorModule.locator()),
        ),
      ],
      child: child,
    );
  }
}
