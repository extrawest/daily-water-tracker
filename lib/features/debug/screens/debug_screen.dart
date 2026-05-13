import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:flutter_bloc_project_starter/features/debug/cubit/debug_cubit.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';

import '../widgets/debug_section_card.dart';
import '../widgets/fcm_token_widget.dart';
import '../widgets/reminders_debug_panel.dart';
import '../widgets/topic_subscription_widget.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DebugCubit(messaging: InjectorModule.locator<MessagingService>())
            ..load(),
      child: const _DebugScreenContent(),
    );
  }
}

class _DebugScreenContent extends StatelessWidget {
  const _DebugScreenContent();

  @override
  Widget build(BuildContext context) {
    final bgColor = const Color(0xFFF4F8FB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'FCM Debug',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                const _SectionHeader(title: 'DEVICE ID'),
                const DebugSectionCard(child: FcmTokenWidget()),
                const SizedBox(height: 24),
                const _SectionHeader(title: 'SUBSCRIPTIONS'),
                const DebugSectionCard(child: TopicSubscriptionWidget()),
                if (flutterFlavor.isDev) ...[
                  const SizedBox(height: 24),
                  const _SectionHeader(title: 'REMINDERS STATUS'),
                  const DebugSectionCard(child: RemindersDebugPanel()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
