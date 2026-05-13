import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/features/debug/cubit/debug_cubit.dart';
import 'package:flutter_bloc_project_starter/features/debug/cubit/debug_state.dart';

class TopicSubscriptionWidget extends StatelessWidget {
  const TopicSubscriptionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DebugCubit, DebugState>(
      buildWhen: (p, n) =>
          p.topicBusy != n.topicBusy ||
          p.reminderSubscribed != n.reminderSubscribed,
      builder: (context, state) {
        final isSubscribed = state.reminderSubscribed;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: isSubscribed
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.1),
            child: Icon(
              isSubscribed
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: isSubscribed ? Colors.green : Colors.grey,
            ),
          ),
          title: const Text(
            'Topic: reminder',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            isSubscribed ? 'Subscribed' : 'Not subscribed',
            style: TextStyle(
              color: isSubscribed ? Colors.green : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: state.topicBusy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : CupertinoSwitch(
                  value: isSubscribed,
                  activeColor: Colors.blueAccent,
                  onChanged: (value) {
                    if (value) {
                      context.read<DebugCubit>().subscribeReminder();
                    } else {
                      context.read<DebugCubit>().unsubscribeReminder();
                    }
                  },
                ),
        );
      },
    );
  }
}
