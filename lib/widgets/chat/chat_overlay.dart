import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/visitor_chat_provider.dart';
import 'chat_panel.dart';

class ChatOverlay extends ConsumerWidget {
  const ChatOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(visitorChatProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Stack(
      children: [
        child,
        if (chat.isOpen && isWide)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => ref.read(visitorChatProvider.notifier).closeChat(),
              child: Container(color: Colors.black.withValues(alpha: 0.3)),
            ),
          ),
        const ChatPanel(),
      ],
    );
  }
}
