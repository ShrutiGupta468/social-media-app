import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/activity_entity.dart';
import '../../data/repositories/mock_activity_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

final activityRepositoryProvider = Provider<MockActivityRepository>((ref) {
  return MockActivityRepository();
});

final activityNotificationsProvider = StreamProvider<List<ActivityEntity>>((ref) {
  final me = ref.watch(authControllerProvider).value;
  if (me == null) return Stream.value([]);
  return ref.read(activityRepositoryProvider).getActivities(me.id);
});

final activityUnreadCountProvider = Provider<int>((ref) {
  final activities = ref.watch(activityNotificationsProvider).value ?? [];
  return activities.where((act) => !act.isRead).length;
});

class ActivityActions {
  final Ref _ref;
  ActivityActions(this._ref);

  Future<void> markAllAsRead() async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) return;
    await _ref.read(activityRepositoryProvider).markAllAsRead(me.id);
  }

  Future<void> clearAll() async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) return;
    await _ref.read(activityRepositoryProvider).clearAll(me.id);
  }
}

final activityActionsProvider = Provider<ActivityActions>((ref) {
  return ActivityActions(ref);
});
