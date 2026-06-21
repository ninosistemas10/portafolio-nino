import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/chat/chat_websocket_service.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/visitor_chat_provider.dart';
import 'chat_input_bar.dart';
import 'chat_message_list.dart';
import 'chat_welcome_form.dart';

class ChatPanel extends ConsumerWidget {
  const ChatPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(visitorChatProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    if (!chat.isOpen) return const SizedBox.shrink();

    final panel = Material(
      elevation: 16,
      color: isDark ? AppColors.darkSurface : Colors.white,
      borderRadius: isWide
          ? const BorderRadius.horizontal(left: Radius.circular(20))
          : null,
      child: SafeArea(
        child: Column(
          children: [
            _ChatHeader(isDark: isDark),
            if (!chat.backendAvailable)
              _BackendOfflineBanner(isDark: isDark),
            if (chat.error != null) _ErrorBanner(message: chat.error!),
            Expanded(
              child: chat.hasStarted
                  ? Column(
                      children: [
                        Expanded(child: ChatMessageList(messages: chat.messages)),
                        if (chat.isAdminTyping)
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Nino está escribiendo...',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ChatInputBar(
                          enabled: chat.backendAvailable &&
                              !chat.isLoading &&
                              !chat.isSending,
                          onSend: ref.read(visitorChatProvider.notifier).sendMessage,
                          onTyping: ref.read(visitorChatProvider.notifier).notifyTyping,
                          onStopTyping:
                              ref.read(visitorChatProvider.notifier).stopTyping,
                        ),
                      ],
                    )
                  : ChatWelcomeForm(
                      isLoading: chat.isLoading,
                      onSubmit: (name, email) => ref
                          .read(visitorChatProvider.notifier)
                          .startConversation(name: name, email: email),
                    ),
            ),
          ],
        ),
      ),
    );

    if (isWide) {
      return Positioned(
        right: 0,
        top: 0,
        bottom: 0,
        width: 380,
        child: panel,
      );
    }

    return Positioned.fill(child: panel);
  }
}

class _ChatHeader extends ConsumerWidget {
  const _ChatHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(visitorChatProvider);
    final status = chat.connectionStatus;

    final statusColor = switch (status) {
      WsConnectionStatus.connected => Colors.green,
      WsConnectionStatus.connecting || WsConnectionStatus.reconnecting =>
        Colors.orange,
      WsConnectionStatus.disconnected => Colors.grey,
    };

    final statusText = switch (status) {
      WsConnectionStatus.connected => 'En línea',
      WsConnectionStatus.connecting => 'Conectando...',
      WsConnectionStatus.reconnecting => 'Reconectando...',
      WsConnectionStatus.disconnected => 'Desconectado',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chat con Nino Sistemas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => ref.read(visitorChatProvider.notifier).closeChat(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _BackendOfflineBanner extends StatelessWidget {
  const _BackendOfflineBanner({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Colors.orange.withValues(alpha: 0.15),
      child: const Text(
        'Chat no disponible. El servidor no responde. Usa WhatsApp como alternativa.',
        style: TextStyle(fontSize: 12, color: Colors.orange),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      color: Colors.red.withValues(alpha: 0.1),
      child: Text(
        message,
        style: const TextStyle(fontSize: 12, color: Colors.red),
        textAlign: TextAlign.center,
      ),
    );
  }
}
