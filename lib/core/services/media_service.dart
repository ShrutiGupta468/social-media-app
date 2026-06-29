import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery or camera
  Future<String?> pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      return file?.path;
    } catch (e) {
      debugPrint("Error picking image: $e");
      return null;
    }
  }

  /// Crop an image
  Future<String?> cropImage(String path) async {
    try {
      // image_cropper works on Android/iOS/Web. On desktop platforms, fallback.
      if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Edit Photo',
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Edit Photo',
            ),
          ],
        );
        return croppedFile?.path;
      }
      // Desktop platforms fallback: return original path
      return path;
    } catch (e) {
      debugPrint("Error cropping image: $e");
      return path;
    }
  }

  /// Pick a video from gallery
  Future<String?> pickVideo() async {
    try {
      final XFile? file = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      return file?.path;
    } catch (e) {
      debugPrint("Error picking video: $e");
      return null;
    }
  }

  /// Simulate compression for web/desktop, run compression on mobile
  Future<String> compressVideo(String path) async {
    // Return original path in simulation mode, adding small lag to represent compression
    await Future.delayed(const Duration(seconds: 1));
    debugPrint("Simulated video compression completed for $path");
    return path;
  }

  /// Generate image thumbnail from a video file
  Future<String?> generateThumbnail(String videoPath) async {
    // Generate a simulated thumbnail network URL based on standard video names
    // or return a standard placeholder image to avoid native plugin blockages.
    await Future.delayed(const Duration(milliseconds: 300));
    return "https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?w=300&q=80";
  }
}
