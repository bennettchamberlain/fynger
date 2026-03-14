import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/util/imagepicker.dart';
import 'package:image_picker/image_picker.dart';

class ProfileImagePicker extends StatelessWidget {
  final dynamic imageFile; // Changed to dynamic to support both File and XFile
  final ValueChanged<dynamic> onImageSelected; // Changed to dynamic

  const ProfileImagePicker({
    super.key,
    this.imageFile,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        try {
          final imagePicker = ImagePickerr();
          final XFile? pickedFile = await imagePicker.pickImageFromGallery();

          if (pickedFile != null) {
            if (kIsWeb) {
              // On web, pass XFile directly
              onImageSelected(pickedFile);
            } else {
              // On mobile, convert to File
              onImageSelected(File(pickedFile.path));
            }
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error picking image: $e');
          }
          // Show error message to user if context is available
          // Note: This widget doesn't have direct access to context for SnackBar
          // The error will be logged and can be handled by parent widget if needed
        }
      },
      child: Stack(
        children: [
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CupertinoColors.systemGrey5,
              border: Border.all(color: CupertinoColors.systemGrey3, width: 2),
            ),
            child: ClipOval(
              child: imageFile == null
                  ? Image.asset('images/person.png', fit: BoxFit.cover)
                  : kIsWeb
                  ? FutureBuilder<Uint8List>(
                      future: (imageFile as XFile).readAsBytes(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                          );
                        }
                        return Image.asset(
                          'images/person.png',
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.file(imageFile as File, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CupertinoColors.activeBlue,
                border: Border.all(color: CupertinoColors.white, width: 2),
              ),
              child: Icon(
                CupertinoIcons.camera_fill,
                color: CupertinoColors.white,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
