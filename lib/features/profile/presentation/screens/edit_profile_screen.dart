import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/providers/repository_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _fullNameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late TextEditingController _websiteController;
  late TextEditingController _professionController;
  late TextEditingController _locationController;

  String? _localAvatarPath;
  String? _localCoverPath;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(authControllerProvider).value;
      _fullNameController = TextEditingController(text: user?.fullName ?? '');
      _usernameController = TextEditingController(text: user?.username ?? '');
      _bioController = TextEditingController(text: user?.bio ?? '');
      _websiteController = TextEditingController(text: user?.website ?? '');
      _professionController = TextEditingController(text: user?.profession ?? '');
      _locationController = TextEditingController(text: user?.location ?? '');
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    _professionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onPickAvatar() async {
    final service = ref.read(mediaServiceProvider);
    final path = await service.pickImage(ImageSource.gallery);
    if (path != null) {
      final cropped = await service.cropImage(path);
      setState(() => _localAvatarPath = cropped ?? path);
    }
  }

  void _onPickCover() async {
    final service = ref.read(mediaServiceProvider);
    final path = await service.pickImage(ImageSource.gallery);
    if (path != null) {
      setState(() => _localCoverPath = path);
    }
  }

  void _onSave() async {
    if (_formKey.currentState!.validate()) {
      final current = ref.read(authControllerProvider).value;
      if (current == null) return;

      final updatedUser = current.copyWith(
        fullName: _fullNameController.text.trim(),
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        website: _websiteController.text.trim(),
        profession: _professionController.text.trim(),
        location: _locationController.text.trim(),
      );

      await ref.read(authControllerProvider.notifier).updateProfileDetails(
            updatedUser,
            avatarPath: _localAvatarPath,
            coverPath: _localCoverPath,
          );

      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.value;
    final isLoading = authState.isLoading;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in first.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: isLoading ? null : _onSave,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppStyles.paddingMD,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Cover banner selector
              GestureDetector(
                onTap: _onPickCover,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                        image: DecorationImage(
                          image: _localCoverPath != null
                              ? NetworkImage(_localCoverPath!) as ImageProvider
                              : NetworkImage(user.coverUrl.isNotEmpty ? user.coverUrl : 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600&q=80'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 30),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Avatar Circle selector
              GestureDetector(
                onTap: _onPickAvatar,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      child: CircleAvatar(
                        radius: 42,
                        backgroundImage: _localAvatarPath != null
                            ? NetworkImage(_localAvatarPath!) as ImageProvider
                            : NetworkImage(user.avatarUrl),
                      ),
                    ),
                    const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 24),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Form fields
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (val) => (val == null || val.isEmpty) ? 'Name cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (val) => (val == null || val.isEmpty) ? 'Username cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _websiteController,
                decoration: const InputDecoration(labelText: 'Website link'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _professionController,
                decoration: const InputDecoration(labelText: 'Profession'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
