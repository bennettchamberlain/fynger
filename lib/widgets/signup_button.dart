import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/data/firebase_service/firebase_auth.dart';
import 'package:fynger/util/dialog.dart';
import 'package:fynger/util/exeption.dart';

class SignUpButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController passwordConfirmeController;
  final TextEditingController usernameController;
  final TextEditingController bioController;
  final dynamic imageFile; // Changed to dynamic to support both File and XFile

  const SignUpButton({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.passwordConfirmeController,
    required this.usernameController,
    required this.bioController,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        color: CupertinoColors.black,
        borderRadius: BorderRadius.circular(12.r),
        onPressed: () async {
          try {
            dynamic profileFile;
            if (imageFile == null) {
              profileFile = kIsWeb ? null : File('');
            } else {
              profileFile = imageFile;
            }

            await Authentication().Signup(
              email: emailController.text,
              password: passwordController.text,
              passwordConfirme: passwordConfirmeController.text,
              username: usernameController.text,
              bio: bioController.text,
              profile: profileFile,
            );
          } on exceptions catch (e) {
            dialogBuilder(context, e.message);
          }
        },
        child: Text(
          'Sign up',
          style: TextStyle(
            fontSize: 18.sp,
            color: CupertinoColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
