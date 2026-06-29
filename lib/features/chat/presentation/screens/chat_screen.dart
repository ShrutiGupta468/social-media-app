import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/chat_controller.dart';
import '../../domain/entities/chat_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/providers/repository_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String channelId;
  final String chatName;
  final bool isGroup;

  const ChatScreen({
    required this.channelId,
    required this.chatName,
    required this.isGroup,
    super.key,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTypingLocal = false;
  Timer? _typingTimer;

  // Recording Simulation
  bool _isVoiceRecording = false;
  int _voiceSeconds = 0;
  Timer? _voiceTimer;

  @override
  void initState() {
    super.initState();
    // Mark seen on start
    ref.read(chatActionsProvider).markAsSeen(widget.channelId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _voiceTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged(String text) {
    if (!_isTypingLocal) {
      _isTypingLocal = true;
      ref.read(chatActionsProvider).setTypingStatus(widget.channelId, true);
    }
    
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      _isTypingLocal = false;
      ref.read(chatActionsProvider).setTypingStatus(widget.channelId, false);
    });
  }

  void _onSendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    await ref.read(chatActionsProvider).sendMessage(
          channelId: widget.channelId,
          content: text,
          type: MessageType.text,
        );

    _messageController.clear();
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 100,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _startVoiceRecord() {
    setState(() {
      _isVoiceRecording = true;
      _voiceSeconds = 0;
    });
    _voiceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _voiceSeconds++);
    });
  }

  void _stopVoiceRecord() async {
    _voiceTimer?.cancel();
    setState(() => _isVoiceRecording = false);
    
    if (_voiceSeconds > 0) {
      await ref.read(chatActionsProvider).sendMessage(
            channelId: widget.channelId,
            content: 'Voice Note (${_voiceSeconds}s)',
            type: MessageType.voice,
            localMediaPath: 'mock_voice_recording.mp3',
            durationSeconds: _voiceSeconds,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).value;
    final messagesStream = ref.watch(chatMessagesProvider(widget.channelId));
    final channelData = ref.watch(chatChannelsProvider).value?.firstWhere((c) => c.id == widget.channelId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isTypingTarget = channelData != null && 
        channelData.typingUsers.any((uid) => uid != me?.id);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 40,
        titleSpacing: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                channelData?.avatarUrl ?? 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
                height: 32,
                width: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.chatName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (isTypingTarget)
                  Text(
                    'typing...',
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  )
                else
                  const Text('Active now', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // 1. Messages log list view
          Expanded(
            child: messagesStream.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('Say hello! 👋'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: AppStyles.paddingMD,
                  itemCount: messages.length,
                  itemBuilder: (context, idx) {
                    final msg = messages[idx];
                    final isMe = msg.senderId == me?.id;
                    return _buildMessageBubble(msg, isMe, isDark);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Message error: $err')),
            ),
          ),

          // 2. Typing status bar indicator
          if (_isVoiceRecording)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              color: Colors.red.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic_rounded, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(
                    'Recording voice note... 00:${_voiceSeconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: _stopVoiceRecord,
                    child: const Text('Send', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

          // 3. Message composer inputs bar
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E26) : Colors.grey[50],
                border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
              ),
              child: Row(
                children: [
                  // Photo attach shortcut
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined),
                    onPressed: () async {
                      final service = ref.read(mediaServiceProvider);
                      final path = await service.pickImage(ImageSource.gallery);
                      if (path != null) {
                        await ref.read(chatActionsProvider).sendMessage(
                              channelId: widget.channelId,
                              content: 'Photo upload',
                              type: MessageType.image,
                              localMediaPath: path,
                            );
                      }
                    },
                  ),
                  
                  // Text input
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: _messageController,
                        onChanged: _onTextChanged,
                        decoration: const InputDecoration(
                          hintText: 'Message...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  
                  // Send / Mic toggled actions
                  const SizedBox(width: 8),
                  _messageController.text.trim().isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.send_rounded),
                          color: Theme.of(context).colorScheme.primary,
                          onPressed: _onSendMessage,
                        )
                      : GestureDetector(
                          onLongPress: _startVoiceRecord,
                          onLongPressEnd: (_) => _stopVoiceRecord(),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            ),
                            child: Icon(Icons.mic_rounded, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageEntity msg, bool isMe, bool isDark) {
    final bubbleColor = isMe
        ? Theme.of(context).colorScheme.primary
        : (isDark ? const Color(0xFF2C2C35) : Colors.grey[200]);
    final textColor = isMe ? Colors.white : (isDark ? Colors.white.withOpacity(0.87) : Colors.black87);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // If it's a voice note type
            if (msg.type == MessageType.voice)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow_rounded, color: textColor),
                  const SizedBox(width: 8),
                  Container(
                    height: 4,
                    width: 80,
                    decoration: BoxDecoration(
                      color: textColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '0:${msg.durationSeconds.toString().padLeft(2, '0')}',
                    style: TextStyle(color: textColor, fontSize: 11),
                  ),
                ],
              )
            // If it's an image type
            else if (msg.type == MessageType.image)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  msg.mediaUrl ?? 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=300&q=80',
                  height: 180,
                  width: 140,
                  fit: BoxFit.cover,
                ),
              )
            // Normal text messages
            else
              Text(
                msg.content,
                style: TextStyle(color: textColor, fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }
}
