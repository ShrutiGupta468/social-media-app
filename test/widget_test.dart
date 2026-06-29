import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:social_media_app/core/providers/repository_provider.dart';

void main() {
  group('State Providers Tests', () {
    test('Exposes the correct MockAuthRepository on local configuration modes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final authRepo = container.read(authRepositoryProvider);
      
      // In default config (AppConfig.useFirebase = false), exposes Mock version
      expect(authRepo.runtimeType.toString(), contains('MockAuthRepository'));
    });

    test('Initializes Feed lists properly from local mock databases', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final postRepo = container.read(postRepositoryProvider);
      final posts = await postRepo.getFeedPosts();
      
      // Assure mock database pre-populated records exist
      expect(posts, isNotEmpty);
      expect(posts.first.creatorUsername, isNotEmpty);
    });
  });
}
