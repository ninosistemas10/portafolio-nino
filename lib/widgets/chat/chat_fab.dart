import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/visitor_chat_provider.dart';

class ChatFab extends ConsumerWidget {
  const ChatFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(visitorChatProvider);
    final notifier = ref.read(visitorChatProvider.notifier);

    if (chat.isOpen) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton(
      heroTag: 'chat_fab',
      onPressed: notifier.openChat,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      child: Badge(
        isLabelVisible: chat.unreadCount > 0,
        label: Text('${chat.unreadCount}'),
        child: const Icon(Icons.support_agent_rounded),
      ),
    );
  }
}
