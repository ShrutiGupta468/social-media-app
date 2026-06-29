import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/chat_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/theme/app_styles.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  void _startChat(String userId, String name, String avatar) async {
    final actions = ref.read(chatActionsProvider);
    final channel = await actions.startChat(userId, name, avatar);
    if (mounted) {
      context.push('/chat/${channel.id}?name=$name&isGroup=false');
    }
  }

  @override
  Widget build(BuildContext context) {
    final channelsStream = ref.watch(chatChannelsProvider);
    final searchResults = ref.watch(userSearchProvider(_searchQuery));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 1. Search Bar for starting new conversations
          Padding(
            padding: AppStyles.paddingMD,
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E26) : Colors.grey[200],
                borderRadius: BorderRadius.circular(AppStyles.radiusMD),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                    _isSearching = _searchQuery.isNotEmpty;
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search people to chat...',
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // 2. Chat channels list or search results
          Expanded(
            child: _isSearching
                ? searchResults.when(
                    data: (users) {
                      if (users.isEmpty) {
                        return const Center(child: Text('No creators found.'));
                      }
                      return ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, idx) {
                          final user = users[idx];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(user.avatarUrl, height: 40, width: 40, fit: BoxFit.cover),
                            ),
                            title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('@${user.username}'),
                            onTap: () => _startChat(user.id, user.fullName, user.avatarUrl),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Search error: $err')),
                  )
                : channelsStream.when(
                    data: (channels) {
                      if (channels.isEmpty) {
                        return const Center(child: Text('Your inbox is empty. Start a conversation!'));
                      }
                      return ListView.builder(
                        itemCount: channels.length,
                        itemBuilder: (context, idx) {
                          final channel = channels[idx];
                          final name = channel.name;
                          final avatar = channel.avatarUrl;
                          final lastMsg = channel.lastMessage?.content ?? 'No messages yet';
                          final isTyping = channel.typingUsers.isNotEmpty;

                          return ListTile(
                            leading: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Image.network(avatar, height: 48, width: 48, fit: BoxFit.cover),
                                ),
                                // Online indicators
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    height: 12,
                                    width: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            subtitle: Text(
                              isTyping ? 'typing...' : lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isTyping ? Theme.of(context).colorScheme.primary : Colors.grey,
                                fontWeight: isTyping ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            trailing: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('5m ago', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                SizedBox(height: 4),
                                // Unread message dot marker placeholder
                                Icon(Icons.circle_rounded, size: 8, color: Colors.blue),
                              ],
                            ),
                            onTap: () {
                              context.push(
                                '/chat/${channel.id}?name=$name&isGroup=${channel.isGroup}',
                              );
                            },
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error loading inbox: $err')),
                  ),
          ),
        ],
      ),
    );
  }
}
