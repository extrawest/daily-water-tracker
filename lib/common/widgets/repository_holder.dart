import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_water_tracker/common/di/injector_module.dart';
import 'package:daily_water_tracker/data/repositories/repositories.dart';
import 'package:daily_water_tracker/features/app_update/cubit/app_version_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:pub_semver/pub_semver.dart';

class RepositoriesHolder extends StatelessWidget {
  const RepositoriesHolder({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FirestoreRepository>(
          create: (_) => InjectorModule.locator<FirestoreRepository>(),
        ),
        RepositoryProvider<MessagingRepository>(
          create: (_) => InjectorModule.locator<MessagingRepository>(),
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => InjectorModule.locator<StorageRepository>(),
        ),
        RepositoryProvider<AppVersionCubit>(
          create: (context) => AppVersionCubit(
            currentAppVersion: GetIt.I.get<Version>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
