import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/cubit/deep_link_cubit.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/cubit/deep_link_state.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/models/water_link_purpose.dart';

class DeepLinkListeners extends StatelessWidget {
  const DeepLinkListeners({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeepLinkCubit, DeepLinkState>(
      listenWhen: (prev, next) => prev.purpose != next.purpose,
      listener: (context, state) {
        final purpose = state.purpose;
        if (purpose is WaterLinkPurposeShareProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showWithRetry(context, ml: purpose.ml);
          });
        }
      },
      child: child,
    );
  }

  static Future<void> _showWithRetry(
    BuildContext context, {
    required int ml,
  }) async {
    // On cold start, UI can be in transition (Splash -> Home). Retry a few times.
    const attempts = 6;
    const baseDelay = Duration(milliseconds: 120);

    for (var i = 0; i < attempts; i++) {
      await Future<void>.delayed(baseDelay * (i + 1));
      if (!context.mounted) return;

      final overlayContext = rootNavigatorKey.currentContext ?? context;
      final shown = AppSnackBar.showInfo(
        overlayContext,
        title: 'Shared progress',
        message: 'Your friend drank $ml ml today! Keep it up!',
      );

      if (shown) {
        context.read<DeepLinkCubit>().resetPurpose();
        return;
      }
    }
  }
}

