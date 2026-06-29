import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../controllers/activity_controller.dart';
import '../../domain/entities/activity_entity.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../config/app_theme.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activitiesState = ref.watch(activityNotificationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded),
            tooltip: 'Mark all as read',
            onPressed: () {
              ref.read(activityActionsProvider).markAllAsRead();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All notifications marked as read.')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear all',
            onPressed: () {
              ref.read(activityActionsProvider).clearAll();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications cleared.')),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Likes & Comments'),
            Tab(text: 'Follows'),
          ],
        ),
      ),
      body: activitiesState.when(
        data: (activities) {
          if (activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 80,
                    color: Colors.grey.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No activities yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildActivityList(activities, isDark),
              _buildActivityList(
                activities.where((act) => act.type == ActivityType.like || act.type == ActivityType.comment).toList(),
                isDark,
              ),
              _buildActivityList(
                activities.where((act) => act.type == ActivityType.follow).toList(),
                isDark,
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildActivityList(List<ActivityEntity> items, bool isDark) {
    if (items.isEmpty) {
      return const Center(child: Text('Nothing here yet.', style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: AppStyles.paddingMD,
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final item = items[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: AppStyles.glassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            radius: AppStyles.radiusMD,
            borderColor: item.isRead 
                ? Colors.transparent 
                : Theme.of(context).colorScheme.primary.withOpacity(0.2),
            fillColor: isDark 
                ? (item.isRead ? const Color(0xCC13131A) : const Color(0xCC1B1429))
                : (item.isRead ? const Color(0xCCEFEFF5) : const Color(0xCCECE2FF)),
            child: Row(
              children: [
                // Sender Avatar with active glow if unread
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: item.isRead
                            ? null
                            : Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          item.senderAvatarUrl,
                          height: 40,
                          width: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: _buildBadgeIcon(item.type),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Description text details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          children: [
                            TextSpan(
                              text: '${item.senderName} ',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: _getActivityText(item)),
                          ],
                        ),
                      ),
                      if (item.textDetails != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          '"${item.textDetails}"',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(item.createdAt),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                // Post Thumbnail if applicable
                if (item.postMediaUrl != null) ...[
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppStyles.radiusXS),
                    child: Image.network(
                      item.postMediaUrl!,
                      height: 44,
                      width: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBadgeIcon(ActivityType type) {
    IconData iconData;
    Color color;

    switch (type) {
      case ActivityType.like:
        iconData = Icons.favorite_rounded;
        color = const Color(0xFFF43F5E);
        break;
      case ActivityType.comment:
        iconData = Icons.mode_comment_rounded;
        color = const Color(0xFF8B5CF6);
        break;
      case ActivityType.follow:
        iconData = Icons.person_add_alt_1_rounded;
        color = const Color(0xFF10B981);
        break;
      case ActivityType.mention:
        iconData = Icons.alternate_email_rounded;
        color = const Color(0xFF06B6D4);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: Colors.black87,
        shape: BoxShape.circle,
      ),
      child: Icon(
        iconData,
        size: 10,
        color: color,
      ),
    );
  }

  String _getActivityText(ActivityEntity entity) {
    switch (entity.type) {
      case ActivityType.like:
        return 'liked your post.';
      case ActivityType.comment:
        return 'commented on your post.';
      case ActivityType.follow:
        return 'started following you.';
      case ActivityType.mention:
        return 'mentioned you in a post.';
    }
  }

  String _formatTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return DateFormat('MMM d').format(date);
    }
  }
}
