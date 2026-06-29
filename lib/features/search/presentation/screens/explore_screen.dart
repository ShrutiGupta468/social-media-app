import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../../core/theme/app_styles.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  final List<String> _exploreImages = [
    'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=300&q=80',
    'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=300&q=80',
    'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=300&q=80',
    'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=300&q=80',
    'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=300&q=80',
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300&q=80',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&q=80',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300&q=80',
  ];

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(userSearchProvider(_searchQuery));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Sleek Search Input field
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
                  decoration: InputDecoration(
                    hintText: 'Search creators, tags...',
                    prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                    suffixIcon: _isSearching
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _isSearching = false;
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // 2. Suggestions / Explore Grid View Toggle
            Expanded(
              child: _isSearching
                  ? searchResults.when(
                      data: (users) {
                        if (users.isEmpty) {
                          return const Center(child: Text('No creators found matching your query.'));
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                              onTap: () => context.push('/profile/${user.id}'),
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text('Search error: $err')),
                    )
                  : _buildExploreGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.75, // Tall layout cards for Pinterest vibe
      ),
      itemCount: _exploreImages.length,
      itemBuilder: (context, idx) {
        final imgUrl = _exploreImages[idx];

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppStyles.radiusSM),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imgUrl,
                fit: BoxFit.cover,
              ),
              // Soft gradient overlay at bottom
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black45],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Row(
                  children: [
                    const Icon(Icons.play_circle_outline_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${10 + idx}K',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
