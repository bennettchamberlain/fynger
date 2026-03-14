import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerr {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage({
    required ImageSource source,
  }) async {
    try {
      // Check if camera is available when using camera source
      if (source == ImageSource.camera) {
        if (!kIsWeb && !Platform.isAndroid && !Platform.isIOS) {
          throw Exception('Camera is not available on this platform');
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      return image;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print('Platform error picking image: ${e.code} - ${e.message}');
      }
      
      // Handle permission denied errors
      if (e.code == 'photo_access_denied' || 
          e.code == 'camera_access_denied' ||
          e.message?.toLowerCase().contains('permission') == true) {
        throw Exception(
          source == ImageSource.camera
              ? 'Camera permission denied. Please enable camera access in Settings.'
              : 'Photo library permission denied. Please enable photo library access in Settings.'
        );
      }
      
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      rethrow;
    }
  }

  Future<XFile?> pickImageFromGallery() async {
    return pickImage(source: ImageSource.gallery);
  }

  Future<XFile?> pickImageFromCamera() async {
    return pickImage(source: ImageSource.camera);
  }

  // Legacy method for backward compatibility
  Future<File> uploadImage(String inputSource) async {
    final source = inputSource == 'camera' || inputSource == 'cammera'
        ? ImageSource.camera
        : ImageSource.gallery;
    
    final XFile? pickedFile = await pickImage(source: source);
    
    if (pickedFile == null) {
      throw Exception('No image was selected');
    }

    // Convert XFile to File for non-web platforms
    if (kIsWeb) {
      // On web, we can't use File directly, so we'll need to handle this differently
      // For now, throw an error indicating web needs special handling
      throw UnsupportedError(
        'File operations not supported on web. Use XFile directly.',
      );
    }

    return File(pickedFile.path);
  }
}
