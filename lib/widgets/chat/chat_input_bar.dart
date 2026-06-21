import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.enabled,
    required this.onSend,
    required this.onTyping,
    required this.onStopTyping,
  });

  final bool enabled;
  final Future<void> Function(String content) onSend;
  final VoidCallback onTyping;
  final VoidCallback onStopTyping;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();
  Timer? _typingTimer;
  bool _isSending = false;

  @override
  void dispose() {
    _typingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (value.isNotEmpty) {
      widget.onTyping();
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), widget.onStopTyping);
    } else {
      widget.onStopTyping();
    }
  }

  Future<void> sendMessage(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || _isSending || !widget.enabled) return;

    setState(() => _isSending = true);
    _controller.clear();
    widget.onStopTyping();

    try {
      await widget.onSend(trimmed);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled && !_isSending,
              onChanged: _onChanged,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => sendMessage(_controller.text),
              decoration: InputDecoration(
                hintText: 'Escribe tu mensaje...',
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: widget.enabled && !_isSending
                ? () => sendMessage(_controller.text)
                : null,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
