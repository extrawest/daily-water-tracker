import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/features/app_update/cubit/app_version_cubit.dart';

class AppUpdateRequiredScreen extends StatelessWidget {
  const AppUpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('App update required'),
            const SizedBox(height: 5),
            const Text('Please update the app to the latest version'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.read<AppVersionCubit>().updateApp(),
              child: Text(Platform.isAndroid ? 'Instant update' : 'Update app'),
            ),
          ],
        ),
      ),
    );
  }
}
