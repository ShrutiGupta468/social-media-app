import 'dart:async';
import '../../domain/entities/activity_entity.dart';

class MockActivityRepository {
  final List<ActivityEntity> _activities = [];
  final _activityController = StreamController<List<ActivityEntity>>.broadcast();

  MockActivityRepository() {
    _initMockActivities();
  }

  void _initMockActivities() {
    _activities.addAll([
      ActivityEntity(
        id: 'act_1',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        type: ActivityType.like,
        postMediaUrl: 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=300&q=80',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        isRead: false,
      ),
      ActivityEntity(
        id: 'act_2',
        senderId: 'user_marcus',
        senderName: 'Marcus Beats',
        senderAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        type: ActivityType.follow,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      ActivityEntity(
        id: 'act_3',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        type: ActivityType.comment,
        postMediaUrl: 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=300&q=80',
        textDetails: 'This track layout looks absolutely stunning!',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: true,
      ),
      ActivityEntity(
        id: 'act_4',
        senderId: 'user_marcus',
        senderName: 'Marcus Beats',
        senderAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        type: ActivityType.mention,
        postMediaUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=300&q=80',
        textDetails: 'Check the audio output here @Sahil',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ]);
    _activityController.add(_activities);

    // Simulate a new notification arriving after 30 seconds
    Timer(const Duration(seconds: 30), () {
      final newAct = ActivityEntity(
        id: 'act_${DateTime.now().millisecondsSinceEpoch}',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        type: ActivityType.like,
        postMediaUrl: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400&q=80',
        createdAt: DateTime.now(),
        isRead: false,
      );
      _activities.insert(0, newAct);
      _activityController.add(_activities);
    });
  }

  Stream<List<ActivityEntity>> getActivities(String userId) {
    Timer.run(() => _activityController.add(_activities));
    return _activityController.stream;
  }

  Future<void> markAllAsRead(String userId) async {
    for (int i = 0; i < _activities.length; i++) {
      _activities[i] = _activities[i].copyWith(isRead: true);
    }
    _activityController.add(_activities);
  }

  Future<void> clearAll(String userId) async {
    _activities.clear();
    _activityController.add(_activities);
  }
}
